package com.hango.platform.controller;

import com.hango.platform.dto.ai.AiHealthResponse;
import com.hango.platform.dto.ai.SendMessageRequest;
import com.hango.platform.dto.ai.SendMessageResponse;
import com.hango.platform.entity.AIConversation;
import com.hango.platform.security.SecurityUtil;
import com.hango.platform.service.AIAssistantService;
import com.hango.platform.service.GeminiClientService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/ai-assistant")
@RequiredArgsConstructor
public class AIAssistantController {

    private final AIAssistantService aiAssistantService;
    private final GeminiClientService geminiClientService;

    /** UC-31: gửi câu hỏi tới AI Assistant, giới hạn trong phạm vi 1 bài học cụ thể. */
    @PostMapping("/messages")
    public ResponseEntity<SendMessageResponse> sendMessage(@Valid @RequestBody SendMessageRequest request) {
        Long learnerId = getSafeUserId();
        return ResponseEntity.ok(aiAssistantService.sendMessage(learnerId, request));
    }

    /** Xem lại lịch sử các cuộc hội thoại với AI Assistant. */
    @GetMapping("/conversations")
    public ResponseEntity<List<AIConversation>> getConversations() {
        Long learnerId = getSafeUserId();
        return ResponseEntity.ok(aiAssistantService.getConversationHistory(learnerId));
    }

    @GetMapping("/status")
    public ResponseEntity<AiHealthResponse> getStatus() {
        return ResponseEntity.ok(geminiClientService.checkAvailability());
    }

    /** Hàm helper lấy UserId từ Security Context một cách an toàn, tránh ClassCastException */
    private Long getSafeUserId() {
        try {
            Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
            if (principal instanceof Long) {
                return (Long) principal;
            } else if (principal instanceof String) {
                return Long.parseLong((String) principal);
            } else {
                return Long.parseLong(principal.toString());
            }
        } catch (Exception e) {
            // Fallback quay lại dùng SecurityUtil nếu có cấu hình đặc biệt khác
            return SecurityUtil.getCurrentUserId();
        }
    }
}