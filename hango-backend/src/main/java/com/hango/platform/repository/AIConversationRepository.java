package com.hango.platform.repository;

import com.hango.platform.entity.AIConversation;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface AIConversationRepository extends JpaRepository<AIConversation, Long> {

    List<AIConversation> findByLearnerIdOrderByStartedAtDesc(Long learnerId);

    Optional<AIConversation> findByIdAndLearnerId(Long id, Long learnerId);
}