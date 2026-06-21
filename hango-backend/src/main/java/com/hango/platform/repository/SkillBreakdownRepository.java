package com.hango.platform.repository;

import com.hango.platform.entity.SkillBreakdown;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SkillBreakdownRepository extends JpaRepository<SkillBreakdown, Long> {
    List<SkillBreakdown> findByExamResultId(Long examResultId);
}