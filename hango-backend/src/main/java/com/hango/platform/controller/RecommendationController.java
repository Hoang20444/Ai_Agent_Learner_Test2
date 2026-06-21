package com.hango.platform.controller;

import com.hango.platform.dto.recommendation.CourseRecommendationDto;
import com.hango.platform.security.SecurityUtil;
import com.hango.platform.service.RecommendationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/recommendations")
@RequiredArgsConstructor
public class RecommendationController {

    private final RecommendationService recommendationService;

    /** UC-30: gợi ý khóa học dựa trên điểm yếu từ lần thi gần nhất của learner đang đăng nhập. */
    @GetMapping("/courses")
    public ResponseEntity<List<CourseRecommendationDto>> getRecommendedCourses() {
        Long learnerId = SecurityUtil.getCurrentUserId();
        return ResponseEntity.ok(recommendationService.getRecommendationsForLearner(learnerId));
    }
}