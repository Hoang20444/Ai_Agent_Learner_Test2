package com.hango.platform.service;

import com.hango.platform.dto.exam.ExamResultResponse;
import com.hango.platform.dto.exam.SubmitExamRequest;
import com.hango.platform.entity.*;
import com.hango.platform.exception.ApiException;
import com.hango.platform.repository.ExamAttemptRepository;
import com.hango.platform.repository.QuestionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Service chấm bài + phân tích điểm yếu.
 *
 * Luồng nghiệp vụ (theo SRS FT-06):
 *  1. Learner nộp bài (submitExam) -> so khớp đáp án -> tính điểm.
 *  2. Tính % đúng theo từng SkillType (Weakness Analysis - UC-29).
 *  3. Lưu ExamResult + SkillBreakdown -> đây là dữ liệu nguồn cho Recommendation Engine.
 *
 * Yêu cầu hiệu năng AC trong SRS: toàn bộ quá trình này phải xong trong vài giây
 * (không gọi AI ở bước này - đây là rule-based/tính toán thuần, nên rất nhanh).
 */
@Service
@RequiredArgsConstructor
public class ExamGradingService {

    private final ExamAttemptRepository examAttemptRepository;
    private final QuestionRepository questionRepository;

    /** Ngưỡng % đúng dưới mức này được coi là "điểm yếu" cần cải thiện. */
    private static final double WEAKNESS_THRESHOLD = 70.0;

    @Transactional
    public ExamResultResponse submitExam(Long learnerId, SubmitExamRequest request) {

        ExamAttempt attempt = examAttemptRepository.findByIdAndLearnerId(request.getAttemptId(), learnerId)
                .orElseThrow(() -> new ApiException("Không tìm thấy lần làm bài này", HttpStatus.NOT_FOUND));

        if (attempt.getStatus() != ExamAttempt.AttemptStatus.IN_PROGRESS) {
            throw new ApiException("Bài thi này đã được nộp trước đó", HttpStatus.CONFLICT);
        }

        // 1. Chấm từng câu, gom theo SkillType để tính breakdown
        Map<SkillType, int[]> tallyBySkill = new HashMap<>(); // [tổng câu, số câu đúng]
        List<LearnerAnswer> learnerAnswers = new ArrayList<>();
        int correctCount = 0;

        for (SubmitExamRequest.AnswerSubmission submission : request.getAnswers()) {
            Question question = questionRepository.findById(submission.getQuestionId())
                    .orElseThrow(() -> new ApiException(
                            "Câu hỏi #" + submission.getQuestionId() + " không tồn tại", HttpStatus.NOT_FOUND));

            boolean isCorrect = question.getCorrectOption().equalsIgnoreCase(submission.getSelectedOption());
            if (isCorrect) correctCount++;

            learnerAnswers.add(LearnerAnswer.builder()
                    .attempt(attempt)
                    .question(question)
                    .selectedOption(submission.getSelectedOption())
                    .isCorrect(isCorrect)
                    .build());

            int[] tally = tallyBySkill.computeIfAbsent(question.getSkillType(), k -> new int[2]);
            tally[0]++; // tổng câu của skill này
            if (isCorrect) tally[1]++; // số câu đúng của skill này
        }

        attempt.getAnswers().addAll(learnerAnswers);
        attempt.setStatus(ExamAttempt.AttemptStatus.SUBMITTED);
        attempt.setSubmittedAt(LocalDateTime.now());

        int totalQuestions = request.getAnswers().size();
        double score = totalQuestions == 0 ? 0.0 : Math.round((correctCount * 10.0 / totalQuestions) * 100) / 100.0;
        attempt.setScore(score);

        // 2. Tạo SkillBreakdown cho từng SkillType xuất hiện trong bài thi
        List<SkillBreakdown> breakdowns = new ArrayList<>();
        for (Map.Entry<SkillType, int[]> entry : tallyBySkill.entrySet()) {
            int total = entry.getValue()[0];
            int correct = entry.getValue()[1];
            double accuracy = Math.round((correct * 100.0 / total) * 100) / 100.0;

            breakdowns.add(SkillBreakdown.builder()
                    .skillType(entry.getKey())
                    .totalQuestions(total)
                    .correctCount(correct)
                    .accuracyPercentage(accuracy)
                    .build());
        }

        // 3. Gói thành ExamResult và gắn ngược lại vào attempt (cascade sẽ lưu cùng lúc)
        ExamResult examResult = ExamResult.builder()
                .examAttempt(attempt)
                .totalScore(score)
                .totalQuestions(totalQuestions)
                .correctCount(correctCount)
                .skillBreakdowns(breakdowns)
                .build();
        breakdowns.forEach(b -> b.setExamResult(examResult));
        attempt.setExamResult(examResult);

        examAttemptRepository.save(attempt); // cascade lưu ExamResult + SkillBreakdown + LearnerAnswer

        return buildResponse(examResult, breakdowns);
    }

    private ExamResultResponse buildResponse(ExamResult examResult, List<SkillBreakdown> breakdowns) {

        List<ExamResultResponse.SkillBreakdownDto> breakdownDtos = breakdowns.stream()
                .map(b -> ExamResultResponse.SkillBreakdownDto.builder()
                        .skillType(b.getSkillType())
                        .totalQuestions(b.getTotalQuestions())
                        .correctCount(b.getCorrectCount())
                        .accuracyPercentage(b.getAccuracyPercentage())
                        .build())
                .collect(Collectors.toList());

        // Điểm yếu = các skill có % đúng dưới ngưỡng, sắp từ yếu nhất (accuracy thấp nhất) lên
        List<SkillType> weakSkills = breakdowns.stream()
                .filter(b -> b.getAccuracyPercentage() < WEAKNESS_THRESHOLD)
                .sorted(Comparator.comparingDouble(SkillBreakdown::getAccuracyPercentage))
                .map(SkillBreakdown::getSkillType)
                .collect(Collectors.toList());

        return ExamResultResponse.builder()
                .examResultId(examResult.getId())
                .totalScore(examResult.getTotalScore())
                .totalQuestions(examResult.getTotalQuestions())
                .correctCount(examResult.getCorrectCount())
                .skillBreakdowns(breakdownDtos)
                .weakSkills(weakSkills)
                .build();
    }
}