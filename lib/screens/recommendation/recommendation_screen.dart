import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/recommendation.dart';
import '../../services/app_state.dart';
import '../../utils/app_theme.dart';
import '../../utils/skill_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_header.dart';
import '../course/course_list_screen.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  late Future<List<CourseRecommendation>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().fetchRecommendations();
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().fetchRecommendations());
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: FutureBuilder<List<CourseRecommendation>>(
        future: _future,
        builder: (context, snapshot) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Gợi ý khóa học',
                  subtitle:
                      'Rule-based recommendation dựa trên phân tích bài thi gần nhất.',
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
                    icon: Icons.insights_rounded,
                    title: 'Chưa có gợi ý',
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
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Không có khóa học cần ưu tiên',
                    message:
                        'Backend không trả gợi ý nào cho lần thi gần nhất của bạn.',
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
                      mainAxisExtent: 252,
                    ),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) => _RecommendationCard(
                      item: snapshot.data![index],
                      onOpen: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CourseDetailScreen(
                            courseId: snapshot.data![index].courseId,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.item, required this.onOpen});

  final CourseRecommendation item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final accuracy = item.currentAccuracy.clamp(0, 100) / 100;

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
                      Icons.menu_book_rounded,
                      color: AppTheme.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.courseTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.courseDescription.isEmpty
                    ? 'Khóa học được đề xuất từ backend.'
                    : item.courseDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Chip(label: Text(skillLabel(item.targetSkill))),
                  const Spacer(),
                  Text(
                    '${item.currentAccuracy.toStringAsFixed(0)}%',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: accuracy.toDouble(),
                  minHeight: 9,
                  color: item.currentAccuracy < 70
                      ? const Color(0xFFE11D48)
                      : AppTheme.emerald,
                  backgroundColor: const Color(0xFFEAF3EE),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Text(
                  item.reason,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
