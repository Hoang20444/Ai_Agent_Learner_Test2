package com.hango.platform.entity;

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
 * Khóa học chuyên biệt tập trung vào một kỹ năng/dạng bài cụ thể.
 * Đây là đơn vị mà AI Assistant sẽ giới hạn phạm vi trả lời (NAC-01 trong FT-08),
 * và cũng là đơn vị mà Recommendation Engine (FT-07) gợi ý dựa trên điểm yếu.
 */
@Entity
@Table(name = "courses")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Course {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    /**
     * Kỹ năng chính mà khóa học này nhắm tới.
     * Đây là trường QUAN TRỌNG NHẤT cho Recommendation Engine:
     * khi learner yếu SkillType X -> hệ thống tìm Course có primarySkill = X.
     */
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private SkillType primarySkill;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private DifficultyLevel targetDifficulty;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private CourseStatus status = CourseStatus.DRAFT;

    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @OneToMany(mappedBy = "course", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Section> sections = new ArrayList<>();

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
    }

    public enum CourseStatus {
        DRAFT, IN_REVIEW, PUBLISHED, ARCHIVED
    }
}