package com.hango.platform.repository;

import com.hango.platform.entity.Enrollment;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface EnrollmentRepository extends JpaRepository<Enrollment, Long> {
    List<Enrollment> findByLearnerId(Long learnerId);
    boolean existsByLearnerIdAndCourseId(Long learnerId, Long courseId);
}