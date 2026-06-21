package com.hango.platform.repository;

import com.hango.platform.entity.ExamResult;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ExamResultRepository extends JpaRepository<ExamResult, Long> {
    Optional<ExamResult> findByExamAttemptId(Long examAttemptId);
}