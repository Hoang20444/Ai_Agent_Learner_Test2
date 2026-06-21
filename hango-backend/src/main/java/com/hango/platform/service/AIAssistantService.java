package com.hango.platform.service;

import com.hango.platform.dto.ai.SendMessageRequest;
import com.hango.platform.dto.ai.SendMessageResponse;
import com.hango.platform.entity.*;
import com.hango.platform.exception.ApiException;
import com.hango.platform.repository.AIConversationRepository;
import com.hango.platform.repository.LessonRepository;
import com.hango.platform.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * AI Learning Assistant (FT-08 / UC-31) - service điều phối chính.
 *
 * Đây là nơi 3 lớp guardrail được áp dụng theo đúng thứ tự đã thống nhất:
 *
 * LỚP 2 (backend context check): bắt buộc mọi conversation phải gắn với 1
 * Lesson
 * tồn tại thật trong hệ thống. AI không bao giờ được hỏi "chat tự do không bối
 * cảnh".
 *
 * LỚP 3 (embedding similarity): trước khi gọi Gemini, kiểm tra câu hỏi của
 * learner
 * có liên quan ngữ nghĩa tới nội dung bài học không. Nếu không -> chặn ngay,
 * trả về câu trả lời "từ chối khéo léo" có sẵn, KHÔNG tốn lượt gọi LLM.
 *
 * LỚP 1 (prompt engineering): nếu qua được lớp 3, mới gọi Gemini với system
 * prompt
 * giới hạn phạm vi (xem AIPromptBuilder) - đây là lớp phòng thủ cuối, xử lý các
 * trường hợp tinh vi mà similarity check chưa bắt được hết.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class AIAssistantService {

        private final AIConversationRepository conversationRepository;
        private final LessonRepository lessonRepository;
        private final UserRepository userRepository;
        private final ScopeGuardrailService scopeGuardrailService;
        private final AIPromptBuilder promptBuilder;
        private final GeminiClientService geminiClientService;

        @Transactional
        public SendMessageResponse sendMessage(Long learnerId, SendMessageRequest request) {

                // LỚP 2: Lesson phải tồn tại thật - đây là "phạm vi" mà mọi guardrail khác dựa
                // vào.
                Lesson lesson = lessonRepository.findById(request.getLessonId())
                                .orElseThrow(() -> new ApiException("Không tìm thấy bài học này",
                                                HttpStatus.NOT_FOUND));

                AIConversation conversation = getOrCreateConversation(learnerId, request, lesson);

                // Lưu message của learner trước (để có lịch sử đầy đủ dù bị chặn hay không)
                AIMessage userMessage = AIMessage.builder()
                                .conversation(conversation)
                                .role(AIMessage.MessageRole.USER)
                                .content(request.getMessage())
                                .build();

                // LỚP 3: embedding similarity check
                ScopeGuardrailService.ScopeCheckResult scopeCheck = scopeGuardrailService.checkScope(lesson,
                                request.getMessage());

                String replyText;
                boolean outOfScope = !scopeCheck.inScope();

                if (outOfScope) {
                        // Bị chặn ở lớp 3 -> KHÔNG gọi Gemini, dùng câu trả lời từ chối có sẵn
                        replyText = promptBuilder.buildOutOfScopeFallback(lesson);
                        log.info("AI guardrail chặn câu hỏi ngoài phạm vi - learnerId={}, lessonId={}, similarity={}",
                                        learnerId, lesson.getId(), scopeCheck.similarityScore());
                } else {
                        // LỚP 1: Xây dựng mảng lịch sử chat (Chat History) gửi kèm sang Gemini
                        List<com.hango.platform.dto.gemini.GeminiGenerateRequest.Content> geminiHistory = new java.util.ArrayList<>();

                        // 1. Map toàn bộ các tin nhắn cũ trong DB (Nếu có)
                        if (conversation.getMessages() != null) {
                                for (AIMessage oldMsg : conversation.getMessages()) {
                                        // Chỉ lấy những tin nhắn không bị guardrail chặn trước đó để tránh làm nhiễu AI
                                        if (Boolean.TRUE.equals(oldMsg.getWasOutOfScope())) {
                                                continue;
                                        }

                                        // Chuyển đổi Role từ Hệ thống của bạn sang định dạng Gemini ("user" hoặc
                                        // "model")
                                        String geminiRole = (oldMsg.getRole() == AIMessage.MessageRole.USER) ? "user"
                                                        : "model";

                                        geminiHistory.add(com.hango.platform.dto.gemini.GeminiGenerateRequest.Content
                                                        .builder()
                                                        .role(geminiRole)
                                                        .parts(List.of(com.hango.platform.dto.gemini.GeminiGenerateRequest.Part
                                                                        .builder()
                                                                        .text(oldMsg.getContent())
                                                                        .build()))
                                                        .build());
                                }
                        }

                        // 2. Thêm chính câu hỏi HIỆN TẠI của người dùng vào cuối mảng lịch sử
                        geminiHistory.add(com.hango.platform.dto.gemini.GeminiGenerateRequest.Content.builder()
                                        .role("user")
                                        .parts(List.of(com.hango.platform.dto.gemini.GeminiGenerateRequest.Part
                                                        .builder()
                                                        .text(request.getMessage())
                                                        .build()))
                                        .build());

                        // 3. Gọi Gemini với System Prompt và Toàn bộ Lịch sử cuộc trò chuyện
                        String systemPrompt = promptBuilder.buildSystemPrompt(lesson);
                        replyText = geminiClientService.generateChatResponse(systemPrompt, geminiHistory);
                }

                userMessage.setWasOutOfScope(outOfScope);

                AIMessage assistantMessage = AIMessage.builder()
                                .conversation(conversation)
                                .role(AIMessage.MessageRole.ASSISTANT)
                                .content(replyText)
                                .wasOutOfScope(false)
                                .build();

                conversation.getMessages().add(userMessage);
                conversation.getMessages().add(assistantMessage);
                conversationRepository.save(conversation);

                return SendMessageResponse.builder()
                                .conversationId(conversation.getId())
                                .reply(replyText)
                                .wasOutOfScope(outOfScope)
                                .build();
        }

        private AIConversation getOrCreateConversation(Long learnerId, SendMessageRequest request, Lesson lesson) {
                if (request.getConversationId() != null) {
                        return conversationRepository.findByIdAndLearnerId(request.getConversationId(), learnerId)
                                        .orElseThrow(() -> new ApiException("Không tìm thấy cuộc hội thoại này",
                                                        HttpStatus.NOT_FOUND));
                }

                User learner = userRepository.findById(learnerId)
                                .orElseThrow(() -> new ApiException("Không tìm thấy người dùng", HttpStatus.NOT_FOUND));

                AIConversation newConversation = AIConversation.builder()
                                .learner(learner)
                                .lesson(lesson)
                                .build();

                return conversationRepository.save(newConversation);
        }

        public List<AIConversation> getConversationHistory(Long learnerId) {
                return conversationRepository.findByLearnerIdOrderByStartedAtDesc(learnerId);
        }
}