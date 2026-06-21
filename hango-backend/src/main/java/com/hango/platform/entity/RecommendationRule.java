package com.hango.platform.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "recommendation_rules")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RecommendationRule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "rule_name", nullable = false)
    private String ruleName;

    @Column(columnDefinition = "TEXT")
    private String description;

    // 1. Thêm thuộc tính skillType (Dùng Enum SkillType giống như bên Question/Course)
    @Enumerated(EnumType.STRING)
    @Column(name = "skill_type", nullable = false)
    private SkillType skillType;

    @Column(name = "threshold_percentage")
    private Double thresholdPercentage;

    // 2. Thêm thuộc tính active để bật/tắt rule
    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    // 3. Thêm thuộc tính priority để sắp xếp thứ tự ưu tiên áp dụng rule
    @Column(name = "priority", nullable = false)
    private int priority;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "recommended_course_id")
    private Course recommendedCourse;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
    }
}