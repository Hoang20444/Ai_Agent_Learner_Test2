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

@Entity
@Table(name = "exam_attempts")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ExamAttempt {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /**
     * @JsonIgnore: KHÔNG serialize toàn bộ User (chứa passwordHash) ra JSON response.
     * Controller chỉ cần biết learnerId qua SecurityUtil, không cần trả User lồng trong response.
     */
    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "learner_id", nullable = false)
    private User learner;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "exam_id", nullable = false)
    private Exam exam;

    @Column(nullable = false)
    private LocalDateTime startedAt;

    private LocalDateTime submittedAt;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private AttemptStatus status = AttemptStatus.IN_PROGRESS;

    /** Điểm số cuối cùng, thang điểm 0-10 (theo chuẩn điểm THPTQG). */
    private Double score;

    @OneToMany(mappedBy = "attempt", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<LearnerAnswer> answers = new ArrayList<>();

    /** Liên kết 1-1 tới báo cáo phân tích điểm yếu được sinh ra sau khi nộp bài. */
    @OneToOne(mappedBy = "examAttempt", cascade = CascadeType.ALL, orphanRemoval = true)
    private ExamResult examResult;

    public enum AttemptStatus {
        IN_PROGRESS, SUBMITTED, AUTO_SUBMITTED // AUTO_SUBMITTED khi hết giờ (AC-03 trong SRS)
    }
}