import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/exam_models.dart';
import '../../services/app_state.dart';
import '../../utils/app_theme.dart';
import '../../utils/skill_labels.dart';
import 'exam_result_screen.dart';

class TakeExamScreen extends StatefulWidget {
  const TakeExamScreen({super.key, required this.exam, required this.attempt});

  final Exam exam;
  final ExamAttempt attempt;

  @override
  State<TakeExamScreen> createState() => _TakeExamScreenState();
}

class _TakeExamScreenState extends State<TakeExamScreen> {
  final _pageController = PageController();
  final Map<int, String?> _answers = {};
  Timer? _timer;
  late int _remainingSeconds;
  int _index = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.exam.durationMinutes * 60;
    for (final question in widget.exam.questions) {
      _answers[question.id] = null;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _submitting) return;
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _submit(auto: true);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _submit({bool auto = false}) async {
    if (_submitting) return;
    if (!auto) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Nộp bài?'),
          content: Text(
            'Bạn đã trả lời ${_answers.values.where((e) => e != null).length}/${_answers.length} câu.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Xem lại'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Nộp bài'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await context.read<AppState>().submitExam(
            widget.attempt.id,
            _answers,
          );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              ExamResultScreen(result: result, examTitle: widget.exam.title),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
      if (mounted) setState(() => _submitting = false);
    }
  }

  String get _clock {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.exam.questions;
    final progress = questions.isEmpty ? 0.0 : (_index + 1) / questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exam.title),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Chip(
                avatar: const Icon(Icons.timer_outlined, size: 18),
                label: Text(
                  _clock,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                backgroundColor: _remainingSeconds < 300
                    ? const Color(0xFFFFF1F2)
                    : Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: questions.isEmpty
          ? const Center(child: Text('Đề thi chưa có câu hỏi để hiển thị.'))
          : Column(
              children: [
                LinearProgressIndicator(value: progress, minHeight: 6),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      final question = questions[index];
                      return _QuestionView(
                        index: index,
                        total: questions.length,
                        question: question,
                        selected: _answers[question.id],
                        onChanged: (label) =>
                            setState(() => _answers[question.id] = label),
                      );
                    },
                  ),
                ),
                _ExamFooter(
                  index: _index,
                  total: questions.length,
                  answered: _answers.values.where((e) => e != null).length,
                  submitting: _submitting,
                  onPrevious: _index == 0
                      ? null
                      : () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          ),
                  onNext: _index == questions.length - 1
                      ? null
                      : () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          ),
                  onSubmit: () => _submit(),
                ),
              ],
            ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.index,
    required this.total,
    required this.question,
    required this.selected,
    required this.onChanged,
  });

  final int index;
  final int total;
  final Question question;
  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text('Câu ${index + 1}/$total')),
                  Chip(label: Text(skillLabel(question.skillType))),
                  Chip(label: Text(difficultyLabel(question.difficulty))),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                question.content,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 20),
              ...question.options.map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _OptionTile(
                    option: option,
                    selected: selected == option.label,
                    onTap: () => onChanged(option.label),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final QuestionOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color:
            selected ? AppTheme.emerald.withValues(alpha: .08) : Colors.white,
        border: Border.all(
          color: selected ? AppTheme.emerald : AppTheme.line,
          width: selected ? 1.6 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    selected ? AppTheme.emerald : const Color(0xFFEAF3EE),
                child: Text(
                  option.label,
                  style: TextStyle(
                    color: selected ? Colors.white : AppTheme.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.content,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamFooter extends StatelessWidget {
  const _ExamFooter({
    required this.index,
    required this.total,
    required this.answered,
    required this.submitting,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
  });

  final int index;
  final int total;
  final int answered;
  final bool submitting;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Text(
              '$answered/$total đã chọn',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            IconButton.outlined(
              tooltip: 'Câu trước',
              onPressed: submitting ? null : onPrevious,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: 'Câu tiếp',
              onPressed: submitting ? null : onNext,
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: submitting ? null : onSubmit,
              icon: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: const Text('Nộp bài'),
            ),
          ],
        ),
      ),
    );
  }
}
