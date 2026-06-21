package com.hango.platform.repository;

import com.hango.platform.entity.Exam;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ExamRepository extends JpaRepository<Exam, Long> {
    List<Exam> findByStatus(Exam.ExamStatus status);
}