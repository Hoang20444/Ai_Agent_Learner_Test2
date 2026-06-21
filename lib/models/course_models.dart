class CourseSummary {
  const CourseSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.primarySkill,
    required this.targetDifficulty,
    required this.lessonCount,
  });

  final int id;
  final String title;
  final String description;
  final String primarySkill;
  final String targetDifficulty;
  final int lessonCount;

  factory CourseSummary.fromJson(Map<String, dynamic> json) {
    return CourseSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Khóa học',
      description: json['description'] as String? ?? '',
      primarySkill: json['primarySkill'] as String? ?? '',
      targetDifficulty: json['targetDifficulty'] as String? ?? '',
      lessonCount: (json['lessonCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class CourseDetail {
  const CourseDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.primarySkill,
    required this.targetDifficulty,
    required this.sections,
  });

  final int id;
  final String title;
  final String description;
  final String primarySkill;
  final String targetDifficulty;
  final List<CourseSection> sections;

  factory CourseDetail.fromJson(Map<String, dynamic> json) {
    return CourseDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Khóa học',
      description: json['description'] as String? ?? '',
      primarySkill: json['primarySkill'] as String? ?? '',
      targetDifficulty: json['targetDifficulty'] as String? ?? '',
      sections: (json['sections'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CourseSection.fromJson)
          .toList(),
    );
  }
}

class CourseSection {
  const CourseSection({
    required this.id,
    required this.title,
    required this.orderIndex,
    required this.lessons,
  });

  final int id;
  final String title;
  final int orderIndex;
  final List<CourseLesson> lessons;

  factory CourseSection.fromJson(Map<String, dynamic> json) {
    return CourseSection(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Chương',
      orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
      lessons: (json['lessons'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CourseLesson.fromJson)
          .toList(),
    );
  }
}

class CourseLesson {
  const CourseLesson({
    required this.id,
    required this.title,
    required this.contentText,
    required this.orderIndex,
  });

  final int id;
  final String title;
  final String contentText;
  final int orderIndex;

  factory CourseLesson.fromJson(Map<String, dynamic> json) {
    return CourseLesson(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Bài học',
      contentText: json['contentText'] as String? ?? '',
      orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
    );
  }
}
