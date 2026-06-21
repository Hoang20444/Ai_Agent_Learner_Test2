package com.hango.platform.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "lessons")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Lesson {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    /**
     * Nội dung lý thuyết/bài tập của bài học, dạng text (có thể là markdown/HTML
     * đã được làm sạch). Đây chính là "nguồn sự thật" (source of truth) để:
     *  1. AI Assistant dùng làm context khi giải thích (FT-08, AC-01).
     *  2. Tạo embedding vector phục vụ lớp guardrail similarity-check (xem EmbeddingService).
     */
    @Lob
    @Column(columnDefinition = "LONGTEXT")
    private String contentText;

    @Column(nullable = false)
    private Integer orderIndex;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "section_id", nullable = false)
    private Section section;

    /**
     * Embedding vector của contentText, lưu dưới dạng JSON string (mảng float).
     * MySQL không có kiểu vector native phổ biến trước 8.0/9.0 vector type, nên ta
     * lưu dạng TEXT rồi parse ra float[] khi cần so sánh cosine similarity.
     * Được tính lại (cache) mỗi khi contentText thay đổi - xem LessonService.
     */
    @JsonIgnore
    @Lob
    @Column(columnDefinition = "TEXT")
    private String contentEmbedding;
}