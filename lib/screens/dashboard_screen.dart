import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../widgets/metric_tile.dart';
import '../widgets/section_header.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().session;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: 'Chào ${user?.fullName ?? 'bạn'}',
            subtitle:
                'Học đúng điểm yếu, luyện đúng dạng bài, hỏi AI trong phạm vi bài học.',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid.count(
            crossAxisCount: MediaQuery.sizeOf(context).width >= 900 ? 3 : 1,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio:
                MediaQuery.sizeOf(context).width >= 900 ? 3.2 : 3.6,
            children: const [
              MetricTile(
                icon: Icons.assignment_turned_in_rounded,
                label: 'Module',
                value: 'Exam',
              ),
              MetricTile(
                icon: Icons.insights_rounded,
                label: 'Phân tích',
                value: 'Skill breakdown',
              ),
              MetricTile(
                icon: Icons.psychology_alt_rounded,
                label: 'AI Assistant',
                value: 'Lesson scoped',
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList.list(
            children: [
              _ActionPanel(
                icon: Icons.menu_book_rounded,
                title: 'Vào khóa học',
                body:
                    'Chọn lesson, học lý thuyết hoặc practice với chatbox AI theo đúng ngữ cảnh bài đang mở.',
                button: 'Xem khóa học',
                onTap: () => onSelectTab(2),
              ),
              const SizedBox(height: 12),
              _ActionPanel(
                icon: Icons.assignment_rounded,
                title: 'Làm đề thi đã công bố',
                body:
                    'Lấy đề từ backend, bắt đầu attempt thật, chọn đáp án và nộp bài để hệ thống chấm điểm.',
                button: 'Vào đề thi',
                onTap: () => onSelectTab(1),
              ),
              const SizedBox(height: 12),
              _ActionPanel(
                icon: Icons.auto_awesome_rounded,
                title: 'Nhận gợi ý khóa học',
                body:
                    'Dựa trên bài thi gần nhất, recommendation engine trả về khóa học phù hợp với kỹ năng yếu.',
                button: 'Xem gợi ý',
                onTap: () => onSelectTab(3),
              ),
              const SizedBox(height: 12),
              _ActionPanel(
                icon: Icons.chat_bubble_rounded,
                title: 'Hỏi AI theo bài học',
                body:
                    'Nhập lessonId có trong database để chat với AI Assistant đã được guardrail theo nội dung bài.',
                button: 'Mở AI',
                onTap: () => onSelectTab(4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.icon,
    required this.title,
    required this.body,
    required this.button,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: 34, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(button),
            ),
          ],
        ),
      ),
    );
  }
}
