import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/exam_models.dart';
import '../../services/app_state.dart';
import '../../utils/skill_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_header.dart';
import 'take_exam_screen.dart';

class ExamListScreen extends StatefulWidget {
  const ExamListScreen({super.key});

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  late Future<List<Exam>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().fetchExams();
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().fetchExams());
  }

  Future<void> _start(Exam exam) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final attempt = await context.read<AppState>().startExam(exam.id);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TakeExamScreen(exam: exam, attempt: attempt),
        ),
      );
      _reload();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: FutureBuilder<List<Exam>>(
        future: _future,
        builder: (context, snapshot) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Đề thi',
                  subtitle: 'Danh sách đề PUBLISHED từ backend Spring Boot.',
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
                    title: 'Chưa tải được đề thi',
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
                    icon: Icons.assignment_late_outlined,
                    title: 'Chưa có đề thi published',
                    message:
                        'Hãy thêm dữ liệu Exam/Question trong database rồi tải lại màn hình này.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  sliver: SliverList.separated(
                    itemCount: snapshot.data!.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final exam = snapshot.data![index];
                      return _ExamCard(exam: exam, onStart: () => _start(exam));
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

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam, required this.onStart});

  final Exam exam;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final skills = exam.questions
        .map((q) => q.skillType)
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    exam.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Làm bài'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  icon: Icons.timer_outlined,
                  label: '${exam.durationMinutes} phút',
                ),
                _Chip(
                  icon: Icons.quiz_outlined,
                  label: '${exam.questions.length} câu',
                ),
                _Chip(icon: Icons.public_rounded, label: exam.status),
              ],
            ),
            if (skills.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: skills
                    .take(6)
                    .map((skill) => _SkillChip(label: skillLabel(skill)))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      side: const BorderSide(color: Color(0xFFDDEBE4)),
      backgroundColor: Colors.white,
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      side: BorderSide.none,
      backgroundColor:
          Theme.of(context).colorScheme.primary.withValues(alpha: .1),
      labelStyle: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
