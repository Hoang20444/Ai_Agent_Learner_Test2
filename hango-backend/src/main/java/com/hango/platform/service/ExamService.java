package com.hango.platform.service;

import com.hango.platform.entity.Exam;
import com.hango.platform.entity.ExamAttempt;
import com.hango.platform.entity.User;
import com.hango.platform.exception.ApiException;
import com.hango.platform.repository.ExamAttemptRepository;
import com.hango.platform.repository.ExamRepository;
import com.hango.platform.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ExamService {

    private final ExamRepository examRepository;
    private final ExamAttemptRepository examAttemptRepository;
    private final UserRepository userRepository;

    public List<Exam> listPublishedExams() {
        return examRepository.findByStatus(Exam.ExamStatus.PUBLISHED);
    }

    public ExamAttempt startAttempt(Long learnerId, Long examId) {
        Exam exam = examRepository.findById(examId)
                .orElseThrow(() -> new ApiException("Không tìm thấy đề thi", HttpStatus.NOT_FOUND));

        if (exam.getStatus() != Exam.ExamStatus.PUBLISHED) {
            throw new ApiException("Đề thi này chưa được công bố", HttpStatus.FORBIDDEN);
        }

        User learner = userRepository.findById(learnerId)
                .orElseThrow(() -> new ApiException("Không tìm thấy người dùng", HttpStatus.NOT_FOUND));

        ExamAttempt attempt = ExamAttempt.builder()
                .learner(learner)
                .exam(exam)
                .startedAt(LocalDateTime.now())
                .status(ExamAttempt.AttemptStatus.IN_PROGRESS)
                .build();

        return examAttemptRepository.save(attempt);
    }

    public List<ExamAttempt> getHistory(Long learnerId) {
        return examAttemptRepository.findByLearnerIdOrderByStartedAtDesc(learnerId);
    }
}