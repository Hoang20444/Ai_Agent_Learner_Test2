import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/ai_models.dart';
import '../../services/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_header.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _lessonId = TextEditingController(text: '1');
  final _message = TextEditingController();
  final _scroll = ScrollController();
  late Future<List<AiConversation>> _future;
  List<AiMessage> _messages = [];
  AiConversation? _selected;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().fetchConversations();
  }

  @override
  void dispose() {
    _lessonId.dispose();
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().fetchConversations());
  }

  void _select(AiConversation conversation) {
    setState(() {
      _selected = conversation;
      _lessonId.text =
          '${conversation.lessonId == 0 ? 1 : conversation.lessonId}';
      _messages = List.of(conversation.messages);
      _error = null;
    });
    _scrollToEnd();
  }

  void _newChat() {
    setState(() {
      _selected = null;
      _messages = [];
      _error = null;
    });
  }

  Future<void> _send() async {
    final lesson = int.tryParse(_lessonId.text.trim());
    final text = _message.text.trim();
    if (lesson == null || lesson <= 0 || text.isEmpty || _sending) return;

    setState(() {
      _sending = true;
      _error = null;
      _messages.add(AiMessage(role: 'USER', content: text));
      _message.clear();
    });
    _scrollToEnd();

    try {
      final response = await context.read<AppState>().sendAiMessage(
            lessonId: lesson,
            conversationId: _selected?.id,
            message: text,
          );
      setState(() {
        _messages.add(
          AiMessage(
            role: 'ASSISTANT',
            content: response.reply,
            wasOutOfScope: response.wasOutOfScope,
          ),
        );
        _selected = _selected == null
            ? AiConversation(
                id: response.conversationId,
                startedAt: DateTime.now(),
                lessonId: lesson,
                lessonTitle: 'Lesson #$lesson',
                messages: List.of(_messages),
              )
            : _selected;
        _future = context.read<AppState>().fetchConversations();
      });
      _scrollToEnd();
    } catch (error) {
      setState(() {
        _error = error.toString();
        _messages.removeLast();
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final history = _HistoryPane(
          future: _future,
          selectedId: _selected?.id,
          onReload: _reload,
          onNew: _newChat,
          onSelect: _select,
        );
        final chat = _ChatPane(
          lessonId: _lessonId,
          message: _message,
          messages: _messages,
          error: _error,
          sending: _sending,
          scroll: _scroll,
          onSend: _send,
        );

        if (!wide) {
          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const SectionHeader(
                  title: 'AI Assistant',
                  subtitle: 'Chat theo lessonId, dùng guardrail từ backend.',
                ),
                const TabBar(
                  tabs: [
                    Tab(text: 'Chat'),
                    Tab(text: 'Lịch sử'),
                  ],
                ),
                Expanded(child: TabBarView(children: [chat, history])),
              ],
            ),
          );
        }

        return Column(
          children: [
            const SectionHeader(
              title: 'AI Assistant',
              subtitle:
                  'Mỗi hội thoại gắn với một lesson để AI trả lời đúng phạm vi học tập.',
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    SizedBox(width: 330, child: history),
                    const SizedBox(width: 12),
                    Expanded(child: chat),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HistoryPane extends StatelessWidget {
  const _HistoryPane({
    required this.future,
    required this.selectedId,
    required this.onReload,
    required this.onNew,
    required this.onSelect,
  });

  final Future<List<AiConversation>> future;
  final int? selectedId;
  final VoidCallback onReload;
  final VoidCallback onNew;
  final ValueChanged<AiConversation> onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNew,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Chat mới'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: 'Tải lại',
                  onPressed: onReload,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<AiConversation>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView(label: 'Đang tải lịch sử...');
                }
                if (snapshot.hasError) {
                  return EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Chưa tải được',
                    message: snapshot.error.toString(),
                  );
                }
                final conversations = snapshot.data ?? const [];
                if (conversations.isEmpty) {
                  return const EmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Chưa có hội thoại',
                    message: 'Bắt đầu bằng cách nhập lessonId và gửi câu hỏi.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: conversations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final item = conversations[index];
                    final selected = item.id == selectedId;
                    final date = item.startedAt == null
                        ? ''
                        : DateFormat('dd/MM HH:mm').format(item.startedAt!);
                    return ListTile(
                      selected: selected,
                      selectedTileColor:
                          AppTheme.emerald.withValues(alpha: .08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      title: Text(
                        item.lessonTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('Lesson #${item.lessonId} • $date'),
                      leading: const Icon(Icons.forum_rounded),
                      onTap: () => onSelect(item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatPane extends StatelessWidget {
  const _ChatPane({
    required this.lessonId,
    required this.message,
    required this.messages,
    required this.error,
    required this.sending,
    required this.scroll,
    required this.onSend,
  });

  final TextEditingController lessonId;
  final TextEditingController message;
  final List<AiMessage> messages;
  final String? error;
  final bool sending;
  final ScrollController scroll;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: lessonId,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Lesson ID',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: messages.isEmpty
                ? const EmptyState(
                    icon: Icons.psychology_alt_rounded,
                    title: 'Hỏi trong phạm vi bài học',
                    message:
                        'Nhập lessonId có trong database và đặt câu hỏi tối đa 500 ký tự.',
                  )
                : ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) =>
                        _MessageBubble(message: messages[index]),
                  ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: _ErrorBanner(message: error!),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: message,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 500,
                    onSubmitted: (_) => onSend(),
                    decoration: const InputDecoration(
                      hintText:
                          'Ví dụ: Giải thích công thức này bằng ví dụ khác...',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  tooltip: 'Gửi',
                  onPressed: sending ? null : onSend,
                  icon: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final AiMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.role == 'USER';
    final color = mine ? AppTheme.emerald : const Color(0xFFEAF3EE);
    final textColor = mine ? Colors.white : AppTheme.ink;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 620),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: message.wasOutOfScope
              ? Border.all(color: const Color(0xFFE11D48))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.wasOutOfScope) ...[
              const Text(
                'Ngoài phạm vi bài học',
                style: TextStyle(
                  color: Color(0xFFE11D48),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              message.content,
              style: TextStyle(color: textColor, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        border: Border.all(color: const Color(0xFFFECACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFBE123C)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF9F1239)),
            ),
          ),
        ],
      ),
    );
  }
}
