package com.hango.platform.entity;

/**
 * Phân loại kỹ năng/dạng bài theo cấu trúc đề thi THPT Quốc gia môn Tiếng Anh.
 * Đây là "trục" chính để tính Weakness Analysis (FT-06) và Recommendation (FT-07).
 *
 * Việt Nam THPTQG Tiếng Anh thường có các nhóm dạng câu hỏi sau (đơn giản hóa cho hệ thống):
 */
public enum SkillType {
    PHONETICS,          // Ngữ âm (trọng âm, phát âm)
    GRAMMAR,             // Ngữ pháp
    VOCABULARY,          // Từ vựng
    READING_COMPREHENSION, // Đọc hiểu
    SENTENCE_TRANSFORMATION, // Biến đổi câu / kết hợp câu
    ERROR_IDENTIFICATION,   // Tìm lỗi sai
    CLOZE_TEST,          // Điền từ vào đoạn văn
    COMMUNICATION        // Giao tiếp (chức năng ngôn ngữ)
}