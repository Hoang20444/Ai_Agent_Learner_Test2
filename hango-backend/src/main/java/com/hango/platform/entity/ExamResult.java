package com.hango.platform.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Báo cáo Weakness Analysis (UC-29) được sinh ra ngay sau khi nộp bài (FT-06: trong 5 giây).
 * Đây là input chính cho Recommendation Engine (FT-07).
 */
@Entity
@Table(name = "exam_results")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ExamResult {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /**
     * @JsonIgnore: tránh vòng lặp serialize JSON (ExamAttempt chứa examResult,
     * examResult lại chứa ngược examAttempt -> vòng lặp vô hạn nếu không chặn).
     * Phía ExamAttempt vẫn serialize examResult bình thường (đó là hướng ta cần hiển thị).
     */
    @JsonIgnore
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "exam_attempt_id", nullable = false, unique = true)
    private ExamAttempt examAttempt;

    @Column(nullable = false)
    private Double totalScore;

    @Column(nullable = false)
    private Integer totalQuestions;

    @Column(nullable = false)
    private Integer correctCount;

    @Column(nullable = false)
    private LocalDateTime generatedAt;

    /** Chi tiết % đúng theo từng SkillType - đây là dữ liệu "điểm yếu" chi tiết. */
    @OneToMany(mappedBy = "examResult", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<SkillBreakdown> skillBreakdowns = new ArrayList<>();

    @PrePersist
    protected void onCreate() {
        this.generatedAt = LocalDateTime.now();
    }
}