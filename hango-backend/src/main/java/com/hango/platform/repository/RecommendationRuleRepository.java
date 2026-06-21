package com.hango.platform.repository;

import com.hango.platform.entity.RecommendationRule;
import com.hango.platform.entity.SkillType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface RecommendationRuleRepository extends JpaRepository<RecommendationRule, Long> {

    /** Lấy các rule đang active cho 1 skillType, sắp theo priority tăng dần (ưu tiên cao trước). */
    List<RecommendationRule> findBySkillTypeAndActiveTrueOrderByPriorityAsc(SkillType skillType);
}