package com.hango.platform.controller;

import com.hango.platform.dto.exam.ExamResultResponse;
import com.hango.platform.dto.exam.SubmitExamRequest;
import com.hango.platform.entity.Exam;
import com.hango.platform.entity.ExamAttempt;
import com.hango.platform.security.SecurityUtil;
import com.hango.platform.service.ExamGradingService;
import com.hango.platform.service.ExamService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/exams")
@RequiredArgsConstructor
public class ExamController {

    private final ExamService examService;
    private final ExamGradingService examGradingService;

    /** UC-24/25: xem danh sách đề thi đã công bố. */
    @GetMapping
    public ResponseEntity<List<Exam>> listExams() {
        return ResponseEntity.ok(examService.listPublishedExams());
    }

    /** UC-26: bắt đầu một lần làm bài mới. */
    @PostMapping("/{examId}/start")
    public ResponseEntity<ExamAttempt> startAttempt(@PathVariable Long examId) {
        Long learnerId = SecurityUtil.getCurrentUserId();
        return ResponseEntity.ok(examService.startAttempt(learnerId, examId));
    }

    /** UC-27/28/29: nộp bài, chấm điểm, và trả về phân tích điểm yếu ngay lập tức. */
    @PostMapping("/submit")
    public ResponseEntity<ExamResultResponse> submitExam(@Valid @RequestBody SubmitExamRequest request) {
        Long learnerId = SecurityUtil.getCurrentUserId();
        return ResponseEntity.ok(examGradingService.submitExam(learnerId, request));
    }

    /** Xem lại lịch sử các lần làm bài của chính mình. */
    @GetMapping("/history")
    public ResponseEntity<List<ExamAttempt>> getHistory() {
        Long learnerId = SecurityUtil.getCurrentUserId();
        return ResponseEntity.ok(examService.getHistory(learnerId));
    }
}