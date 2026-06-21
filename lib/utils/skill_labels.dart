String skillLabel(String? skill) {
  switch (skill) {
    case 'PHONETICS':
      return 'Ngữ âm';
    case 'GRAMMAR':
      return 'Ngữ pháp';
    case 'VOCABULARY':
      return 'Từ vựng';
    case 'READING_COMPREHENSION':
      return 'Đọc hiểu';
    case 'SENTENCE_TRANSFORMATION':
      return 'Biến đổi câu';
    case 'ERROR_IDENTIFICATION':
      return 'Tìm lỗi sai';
    case 'CLOZE_TEST':
      return 'Điền từ';
    case 'COMMUNICATION':
      return 'Giao tiếp';
    default:
      return skill ?? 'Chưa phân loại';
  }
}

String difficultyLabel(String? difficulty) {
  switch (difficulty) {
    case 'KNOWLEDGE':
      return 'Nhận biết';
    case 'COMPREHENSION':
      return 'Thông hiểu';
    case 'APPLICATION':
      return 'Vận dụng';
    case 'HIGH_APPLICATION':
      return 'Vận dụng cao';
    default:
      return difficulty ?? 'Không rõ';
  }
}
