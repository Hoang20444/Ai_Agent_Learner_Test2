package com.hango.platform.service;

import com.hango.platform.dto.recommendation.CourseRecommendationDto;
import com.hango.platform.entity.*;
import com.hango.platform.exception.ApiException;
import com.hango.platform.repository.ExamAttemptRepository;
import com.hango.platform.repository.RecommendationRuleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

/**
 * Recommendation Engine - HOÀN TOÀN rule-based, KHÔNG gọi AI (đúng theo FT-07 trong SRS:
 * "Rule-based recommendation"). Điều này quan trọng vì gợi ý khóa học ảnh hưởng trực tiếp
 * đến quyết định học tập của learner, nên cần minh bạch và có thể giải thích (explainable),
 * khác với AI Assistant (FT-08) là nơi dùng LLM để tương tác tự do trong phạm vi bài học.
 *
 * Luồng (UC-30):
 *  1. Lấy ExamResult gần nhất của learner -> danh sách SkillBreakdown.
 *  2. Với mỗi SkillType có accuracy < threshold của 1 RecommendationRule -> rule đó "khớp".
 *  3. Sắp các rule khớp theo priority, map sang Course, loại trùng Course.
 */
@Service
@RequiredArgsConstructor
public class RecommendationService {

    private final ExamAttemptRepository examAttemptRepository;
    private final RecommendationRuleRepository recommendationRuleRepository;

    private static final List<ExamAttempt.AttemptStatus> COMPLETED_STATUSES =
            List.of(ExamAttempt.AttemptStatus.SUBMITTED, ExamAttempt.AttemptStatus.AUTO_SUBMITTED);

    public List<CourseRecommendationDto> getRecommendationsForLearner(Long learnerId) {

        ExamAttempt latestAttempt = examAttemptRepository
                .findFirstByLearnerIdAndStatusInOrderBySubmittedAtDesc(learnerId, COMPLETED_STATUSES)
                .orElseThrow(() -> new ApiException(
                        "Bạn cần hoàn thành ít nhất một bài thi để nhận gợi ý khóa học", HttpStatus.NOT_FOUND));

        ExamResult examResult = latestAttempt.getExamResult();
        if (examResult == null) {
            throw new ApiException("Chưa có dữ liệu phân tích cho lần thi này", HttpStatus.NOT_FOUND);
        }

        List<CourseRecommendationDto> recommendations = new ArrayList<>();
        Set<Long> seenCourseIds = new HashSet<>(); // tránh gợi ý trùng 1 course nhiều lần

        for (SkillBreakdown breakdown : examResult.getSkillBreakdowns()) {
            List<RecommendationRule> matchedRules = recommendationRuleRepository
                    .findBySkillTypeAndActiveTrueOrderByPriorityAsc(breakdown.getSkillType())
                    .stream()
                    // Rule chỉ "khớp" khi % đúng thực tế của learner THẤP HƠN ngưỡng của rule
                    .filter(rule -> breakdown.getAccuracyPercentage() < rule.getThresholdPercentage())
                    .collect(Collectors.toList());

            for (RecommendationRule rule : matchedRules) {
                Course course = rule.getRecommendedCourse();
                if (course.getStatus() != Course.CourseStatus.PUBLISHED) continue;
                if (seenCourseIds.contains(course.getId())) continue;
                seenCourseIds.add(course.getId());

                recommendations.add(CourseRecommendationDto.builder()
                        .courseId(course.getId())
                        .courseTitle(course.getTitle())
                        .courseDescription(course.getDescription())
                        .targetSkill(breakdown.getSkillType())
                        .currentAccuracy(breakdown.getAccuracyPercentage())
                        .reason(buildReason(breakdown))
                        .build());
            }
        }

        return recommendations;
    }

    private String buildReason(SkillBreakdown breakdown) {
        return String.format(
                "Bạn đang đạt %.0f%% độ chính xác ở phần %s (%d/%d câu đúng) — khóa học này giúp bạn cải thiện kỹ năng này.",
                breakdown.getAccuracyPercentage(),
                describeSkill(breakdown.getSkillType()),
                breakdown.getCorrectCount(),
                breakdown.getTotalQuestions()
        );
    }

    private String describeSkill(SkillType skillType) {
        return switch (skillType) {
            case PHONETICS -> "Ngữ âm";
            case GRAMMAR -> "Ngữ pháp";
            case VOCABULARY -> "Từ vựng";
            case READING_COMPREHENSION -> "Đọc hiểu";
            case SENTENCE_TRANSFORMATION -> "Biến đổi câu";
            case ERROR_IDENTIFICATION -> "Tìm lỗi sai";
            case CLOZE_TEST -> "Điền từ";
            case COMMUNICATION -> "Giao tiếp";
        };
    }
}
