import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course_models.dart';
import '../../services/app_state.dart';
import '../../utils/app_theme.dart';
import '../../utils/skill_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/lesson_ai_chatbox.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_header.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  late Future<List<CourseSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().fetchCourses();
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().fetchCourses());
  }

  Future<void> _openCourse(int courseId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(courseId: courseId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: FutureBuilder<List<CourseSummary>>(
        future: _future,
        builder: (context, snapshot) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Khóa học',
                  subtitle:
                      'Mở khóa học, học lý thuyết hoặc practice với AI theo đúng bài.',
                  trailing: IconButton.filledTonal(
                    tooltip: 'Tải lại',
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(child: LoadingView())
              else if (snapshot.hasError)
                SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Chưa tải được khóa học',
                    message: snapshot.error.toString(),
                    action: FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Thử lại'),
                    ),
                  ),
                )
              else if ((snapshot.data ?? const []).isEmpty)
                const SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Chưa có khóa học',
                    message: 'Backend chưa có course PUBLISHED để hiển thị.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          MediaQuery.sizeOf(context).width >= 980 ? 2 : 1,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 236,
                    ),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final course = snapshot.data![index];
                      return _CourseCard(
                        course: course,
                        onOpen: () => _openCourse(course.id),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onOpen});

  final CourseSummary course;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.emerald.withValues(alpha: .1),
                    child: const Icon(
                      Icons.school_rounded,
                      color: AppTheme.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                course.description.isEmpty
                    ? 'Khóa học luyện theo kỹ năng.'
                    : course.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text(skillLabel(course.primarySkill))),
                  Chip(label: Text(difficultyLabel(course.targetDifficulty))),
                  Chip(label: Text('${course.lessonCount} bài')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final int courseId;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late Future<CourseDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().fetchCourseDetail(widget.courseId);
  }

  Future<void> _openLesson(CourseDetail course, CourseLesson lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonStudyScreen(course: course, lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khóa học')),
      body: FutureBuilder<CourseDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Chưa tải được khóa học',
              message: snapshot.error.toString(),
            );
          }

          final course = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: course.title,
                  subtitle: course.description.isEmpty
                      ? '${skillLabel(course.primarySkill)} • ${difficultyLabel(course.targetDifficulty)}'
                      : course.description,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverList.separated(
                  itemCount: course.sections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final section = course.sections[index];
                    return _SectionLessons(
                      section: section,
                      onOpen: (lesson) => _openLesson(course, lesson),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLessons extends StatelessWidget {
  const _SectionLessons({required this.section, required this.onOpen});

  final CourseSection section;
  final ValueChanged<CourseLesson> onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(section.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            ...section.lessons.map(
              (lesson) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppTheme.emerald.withValues(alpha: .1),
                  child: Text('${lesson.orderIndex}'),
                ),
                title: Text(lesson.title),
                subtitle: const Text('Lý thuyết • Practice'),
                trailing: const Icon(Icons.arrow_forward_rounded),
                onTap: () => onOpen(lesson),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _LessonMode { theory, practice }

class LessonStudyScreen extends StatefulWidget {
  const LessonStudyScreen({
    super.key,
    required this.course,
    required this.lesson,
  });

  final CourseDetail course;
  final CourseLesson lesson;

  @override
  State<LessonStudyScreen> createState() => _LessonStudyScreenState();
}

class _LessonStudyScreenState extends State<LessonStudyScreen> {
  _LessonMode _mode = _LessonMode.theory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.course.title,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.lesson.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 18),
                    SegmentedButton<_LessonMode>(
                      segments: const [
                        ButtonSegment(
                          value: _LessonMode.theory,
                          icon: Icon(Icons.menu_book_rounded),
                          label: Text('Lý thuyết'),
                        ),
                        ButtonSegment(
                          value: _LessonMode.practice,
                          icon: Icon(Icons.edit_note_rounded),
                          label: Text('Practice'),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (value) =>
                          setState(() => _mode = value.first),
                    ),
                    const SizedBox(height: 16),
                    _mode == _LessonMode.theory
                        ? _TheoryLesson(content: widget.lesson.contentText)
                        : _PracticeLesson(lesson: widget.lesson),
                  ],
                ),
              ),
            ),
          ),
          LessonAiChatbox(
            lessonId: widget.lesson.id,
            lessonTitle: widget.lesson.title,
          ),
        ],
      ),
    );
  }
}

class _TheoryLesson extends StatelessWidget {
  const _TheoryLesson({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final paragraphs = content
        .split(RegExp(r'\n{2,}'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: paragraphs.isEmpty
            ? const Text('Bài học chưa có nội dung.')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: paragraphs
                    .map(
                      (paragraph) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          paragraph,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}

class _PracticeLesson extends StatelessWidget {
  const _PracticeLesson({required this.lesson});

  final CourseLesson lesson;

  @override
  Widget build(BuildContext context) {
    final prompts = [
      'Tóm tắt 3 ý quan trọng nhất của bài "${lesson.title}".',
      'Tạo 5 câu luyện tập bám sát nội dung bài "${lesson.title}".',
      'Giải thích lại phần khó nhất trong bài bằng ví dụ khác.',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Practice lesson',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...prompts.map(
              (prompt) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppTheme.emerald,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(prompt)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
