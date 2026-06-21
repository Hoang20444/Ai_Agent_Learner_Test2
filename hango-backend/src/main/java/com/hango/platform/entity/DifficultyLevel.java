package com.hango.platform.entity;

/**
 * Mức độ khó của câu hỏi - dùng để tính Weakness Analysis theo Difficulty
 * (theo FT-07: "Difficulty proficiencies").
 */
public enum DifficultyLevel {
    KNOWLEDGE,      // Nhận biết
    COMPREHENSION,  // Thông hiểu
    APPLICATION,    // Vận dụng
    HIGH_APPLICATION // Vận dụng cao
}