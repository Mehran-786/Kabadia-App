import 'package:flutter/material.dart';
import '../../models/misc_models.dart';
import '../../services/chat_service.dart';
import '../../services/realtime_service.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/kb_widgets.dart';
import '../../widgets/state_views.dart';

// Chat between the seller and the chosen collector (opens after a bid is accepted).
class ChatScreen extends StatefulWidget {
  final String listingId;
  final bool canSend; // admin can only read
  const ChatScreen({super.key, required this.listingId, this.canSend = true});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    RealtimeService.changes.addListener(_onChange); // a new message arrives at once
  }

  @override
  void dispose() {
    RealtimeService.changes.removeListener(_onChange);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onChange() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    try {
      final list = await ChatService.messages(widget.listingId);
      if (widget.canSend) await ChatService.markRead(widget.listingId);
      if (!mounted) return;
      final grew = list.length != _messages.length;
      setState(() {
        _messages = list;
        _loading = false;
        _error = null;
      });
      if (grew) _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      if (!silent) {
        setState(() {
          _error = errorText(e);
          _loading = false;
        });
      }
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await ChatService.send(widget.listingId, text);
      _textController.clear();
      await _load();
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : _messages.isEmpty
                        ? const EmptyView(icon: Icons.chat_bubble_outline, text: 'No messages yet. Say hello!')
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(12),
                            itemCount: _messages.length,
                            itemBuilder: (context, i) {
                              final m = _messages[i];
                              final mine = m.senderId == myId;
                              return Align(
                                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                                  decoration: BoxDecoration(
                                    color: mine ? AppColors.green700 : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: mine ? null : Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(m.body, style: TextStyle(color: mine ? Colors.white : AppColors.green900, fontSize: 15)),
                                      const SizedBox(height: 2),
                                      Text(
                                        formatDate(m.createdAt) + (mine && m.readAt != null ? '  ✓✓' : ''),
                                        style: TextStyle(fontSize: 10, color: mine ? Colors.white70 : AppColors.muted),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
          if (widget.canSend)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        maxLength: 1000,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(hintText: 'Type a message', counterText: ''),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _sending ? null : _send,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
