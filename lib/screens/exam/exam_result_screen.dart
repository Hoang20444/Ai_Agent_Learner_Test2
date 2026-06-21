import 'package:flutter/material.dart';

import '../../models/exam_models.dart';
import '../../utils/app_theme.dart';
import '../../utils/skill_labels.dart';
import '../recommendation/recommendation_screen.dart';

class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({
    super.key,
    required this.result,
    required this.examTitle,
  });

  final ExamResult result;
  final String examTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kết quả')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          examTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                result.totalScore.toStringAsFixed(2),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge
                                    ?.copyWith(
                                      fontSize: 56,
                                      color: AppTheme.emerald,
                                    ),
                              ),
                            ),
                            Text(
                              '${result.correctCount}/${result.totalQuestions} câu đúng',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (result.weakSkills.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Điểm cần cải thiện',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: result.weakSkills
                                .map(
                                  (skill) =>
                                      Chip(label: Text(skillLabel(skill))),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phân tích theo kỹ năng',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        ...result.skillBreakdowns.map(
                          (item) => _SkillBar(item: item),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Gợi ý khóa học')),
                        body: const RecommendationScreen(),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Xem khóa học gợi ý từ điểm yếu'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkillBar extends StatelessWidget {
  const _SkillBar({required this.item});

  final SkillBreakdown item;

  @override
  Widget build(BuildContext context) {
    final value = (item.accuracyPercentage / 100).clamp(0.0, 1.0);
    final weak = item.accuracyPercentage < 70;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  skillLabel(item.skillType),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '${item.correctCount}/${item.totalQuestions} - ${item.accuracyPercentage.toStringAsFixed(0)}%',
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 10,
              backgroundColor: const Color(0xFFEAF3EE),
              color: weak ? const Color(0xFFE11D48) : AppTheme.emerald,
            ),
          ),
        ],
      ),
    );
  }
}
