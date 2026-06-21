import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/exam_models.dart';
import '../../services/app_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_header.dart';

class ExamHistoryScreen extends StatefulWidget {
  const ExamHistoryScreen({super.key});

  @override
  State<ExamHistoryScreen> createState() => _ExamHistoryScreenState();
}

class _ExamHistoryScreenState extends State<ExamHistoryScreen> {
  late Future<List<ExamAttempt>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().fetchHistory();
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().fetchHistory());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ExamAttempt>>(
      future: _future,
      builder: (context, snapshot) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Lịch sử',
                subtitle: 'Các attempt của tài khoản đang đăng nhập.',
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
                  icon: Icons.error_outline_rounded,
                  title: 'Không tải được lịch sử',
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
                  icon: Icons.history_rounded,
                  title: 'Chưa có lần làm bài',
                  message:
                      'Sau khi bắt đầu hoặc nộp bài, lịch sử sẽ xuất hiện tại đây.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverList.separated(
                  itemCount: snapshot.data!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _AttemptCard(attempt: snapshot.data![index]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard({required this.attempt});

  final ExamAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final date = attempt.startedAt == null
        ? 'Không rõ thời gian'
        : DateFormat('HH:mm - dd/MM/yyyy').format(attempt.startedAt!);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: .1),
          child: Icon(
            Icons.assignment_turned_in_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          attempt.exam?.title ?? 'Attempt #${attempt.id}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('$date • ${attempt.status}'),
        trailing: Text(
          attempt.score == null ? '--' : attempt.score!.toStringAsFixed(2),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
