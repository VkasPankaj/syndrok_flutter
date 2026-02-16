// lib/features/chat/presentation/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/chat/data/chat_feedback.dart';

import 'chat_providers.dart';
import 'chat_controller.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String threadId;

  const ChatScreen({super.key, required this.threadId});

  @override
  ConsumerState createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _focusNode = FocusNode();
  int _lastMessageCount = 0;


@override
void didChangeDependencies() {
  super.didChangeDependencies();
  _lastMessageCount = ref.read(chatControllerProvider).length;
}

  @override
  void initState() {
    super.initState();
    if (widget.threadId != "new") {
      Future.microtask(() async {
        final data = await ref.read(threadProvider(widget.threadId).future);
        ref.read(chatControllerProvider.notifier).loadThread(data);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatControllerProvider);

  if (messages.length != _lastMessageCount) {
    _lastMessageCount = messages.length;
    _scrollToBottom();
  }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          context.go('/home');
        }
      },
      child: Scaffold(
        backgroundColor: context.bgAlt,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            _buildStatusBanner(),
            Expanded(
  child: ListView.builder(
    controller: _scroll,
    padding: EdgeInsets.symmetric(
      horizontal: context.spaceMd,
      vertical: context.spaceMd,
    ),
    itemCount: messages.length,
    itemBuilder: (context, i) {
      final msg = messages[i];

      return KeyedSubtree(
        key: ValueKey("${msg.role}-${msg.timestamp}-${msg.content.hashCode}"),
        child: _buildMessageItem(messages, i),
      );
    },
  ),
),

            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: context.bgAlt,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, color: context.text, size: 20),
        onPressed: () => context.go('/home'),
      ),
      title: Text(
        "Syndrok chat",
        style: context.titleMd.copyWith(fontWeight: FontWeight.w600),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Container(
            padding: EdgeInsets.all(context.spaceSm),
            decoration: BoxDecoration(
              color: context.text.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history, color: context.text, size: 20),
          ),
          onPressed: () => context.push('/threads'),
        ),
      ],
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: context.spaceMd),
      child: Text(
        "Always here for you, 24/7",
        style: context.caption.copyWith(
          color: context.muted,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMessageItem(List messages, int i) {
    final msg = messages[i];
    print("Rendering message: ${msg.content} (role: ${msg.role})");
    final isUser = msg.role == "user";
    
    // 🔧 FIXED: Clean the message content
    String content = msg.content?.toString().trim() ?? '';
    
    // Skip empty messages
    if (content.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: context.spaceLg),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Sender + timestamp
          Padding(
            padding: EdgeInsets.only(
              left: isUser ? 0 : 52,
              right: isUser ? 52 : 0,
              bottom: context.spaceSm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isUser ? "You" : "Syndrok",
                  style: context.caption.copyWith(
                    color: context.text.withOpacity(0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  " • ${_getTimestamp()}",
                  style: context.caption.copyWith(
                    color: context.text.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          ),

          // Message bubble + avatar
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isUser) _buildAvatar(isAI: true),
              if (!isUser) SizedBox(width: context.spaceMd),
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: context.spaceMd + 4,
                    vertical: context.spaceMd + 2,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? context.primary : context.surface,
                    borderRadius: BorderRadius.circular(context.radiusLg),
                    boxShadow: [context.shadowMedium],
                  ),
                  child: SelectableText(
                    content,
                    style: context.body.copyWith(
                      height: 1.6,
                      letterSpacing: 0.3,
                      color: isUser ? Colors.white : context.text,
                    ),
                  ),
                ),
              ),
              if (isUser) SizedBox(width: context.spaceMd),
              if (isUser) _buildAvatar(isAI: false),
            ],
          ),

          // Feedback buttons (AI only)
          if (!isUser)
            Padding(
              padding: EdgeInsets.only(left: 52, top: context.spaceSm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _feedbackButton(
                    Icons.thumb_up_outlined,
                    () => _showFeedbackDialog(
                      context,
                      content,
                      i > 0 ? messages[i - 1].content?.toString() ?? '' : "",
                      "positive",
                    ),
                  ),
                  SizedBox(width: context.spaceSm),
                  _feedbackButton(
                    Icons.thumb_down_outlined,
                    () => _showFeedbackDialog(
                      context,
                      content,
                      i > 0 ? messages[i - 1].content?.toString() ?? '' : "",
                      "negative",
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatar({required bool isAI}) {
    final avatarColor = isAI ? const Color(0xFF67E8F9) : const Color(0xFFFFB4A2);
    final iconColor = isAI ? const Color(0xFF1A1A1A) : Colors.white;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: avatarColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: avatarColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          isAI ? Icons.psychology : Icons.person,
          color: iconColor,
          size: 20,
        ),
      ),
    );
  }

  Widget _feedbackButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(context.radiusSm),
      child: Container(
        padding: EdgeInsets.all(context.spaceSm),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(context.radiusSm),
          border: Border.all(color: context.divider),
        ),
        child: Icon(
          icon,
          size: 18,
          color: context.text.withOpacity(0.6),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.all(context.spaceMd),
      decoration: BoxDecoration(
        color: context.bgAlt,
        border: Border(
          top: BorderSide(
            color: context.divider.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(context.radiusFull),
                  border: Border.all(
                    color: context.text.withOpacity(0.1),
                  ),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.body,
                  decoration: InputDecoration(
                    hintText: "Type your message...",
                    hintStyle: context.body.copyWith(color: context.hint),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: context.spaceMd,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            SizedBox(width: context.spaceMd),
            Container(
              decoration: BoxDecoration(
                gradient: context.gradient,
                borderRadius: BorderRadius.circular(context.radiusFull),
                boxShadow: [context.shadowGlow],
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    ref.read(chatControllerProvider.notifier).sendMessage(text);
    _controller.clear();
    _focusNode.unfocus();
  }

  String _getTimestamp() {
    final now = DateTime.now();
    final hour = now.hour == 0 ? 12 : (now.hour > 12 ? now.hour - 12 : now.hour);
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return "${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $period";
  }

  void _showFeedbackDialog(
    BuildContext context,
    String aiResponse,
    String userMessage,
    String category,
  ) {
    final detailsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: dialogContext.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(dialogContext.radiusLg),
          ),
          title: Text(
            category == "positive"
                ? "Send Positive Feedback"
                : "Report Issue",
            style: dialogContext.titleMd.copyWith(fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Help us improve Syndrok by sharing your feedback.",
                style: dialogContext.bodySm.copyWith(
                  color: dialogContext.muted,
                ),
              ),
              SizedBox(height: dialogContext.spaceMd),
              TextField(
                controller: detailsCtrl,
                maxLines: 4,
                style: dialogContext.body,
                decoration: InputDecoration(
                  labelText: "Additional details (optional)",
                  labelStyle: dialogContext.body.copyWith(
                    color: dialogContext.muted,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(dialogContext.radiusMd),
                    borderSide: BorderSide(
                      color: dialogContext.text.withOpacity(0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(dialogContext.radiusMd),
                    borderSide: BorderSide(
                      color: dialogContext.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                "Cancel",
                style: dialogContext.body.copyWith(
                  color: dialogContext.muted,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: dialogContext.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(dialogContext.radiusMd),
                ),
                elevation: 0,
                padding: EdgeInsets.symmetric(
                  horizontal: dialogContext.spaceLg,
                  vertical: dialogContext.spaceMd,
                ),
              ),
              onPressed: () async {
                final req = ChatFeedbackRequest(
                  threadId: widget.threadId,
                  userMessage: userMessage,
                  aiResponse: aiResponse,
                  category: category,
                  details: detailsCtrl.text.trim(),
                );

                try {
                  await ref
                      .read(chatFeedbackProvider.notifier)
                      .sendFeedback(req);

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text("Feedback sent! Thank you."),
                      backgroundColor: context.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radiusMd),
                      ),
                    ),
                  );
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text("Failed to send feedback"),
                      backgroundColor: context.danger,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radiusMd),
                      ),
                    ),
                  );
                }
              },
              child: Text(
                "Submit",
                style: dialogContext.bodyLg.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}