package com.hango.platform.repository;

import com.hango.platform.entity.ExamAttempt;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ExamAttemptRepository extends JpaRepository<ExamAttempt, Long> {

    List<ExamAttempt> findByLearnerIdOrderByStartedAtDesc(Long learnerId);

    Optional<ExamAttempt> findByIdAndLearnerId(Long id, Long learnerId);

    /** Lấy lần làm bài SUBMITTED gần nhất của learner - dùng để biết "điểm yếu hiện tại". */
    Optional<ExamAttempt> findFirstByLearnerIdAndStatusInOrderBySubmittedAtDesc(
            Long learnerId, List<ExamAttempt.AttemptStatus> statuses);
}