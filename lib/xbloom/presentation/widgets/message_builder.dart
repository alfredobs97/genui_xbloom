import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:genui/genui.dart';
import 'package:genui_xbloom/xbloom/genui/xbloom_genui.dart';

class MessageBuilder extends StatelessWidget {
  final Message message;
  final SurfaceController surfaceController;

  const MessageBuilder({super.key, required this.message, required this.surfaceController});

  @override
  Widget build(BuildContext context) {
    final bool isUser = message is UserMessage;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (message is UserMessage || message is ModelMessage) _buildTextBubble(context, isUser),
          if (message is SurfaceAddedMessage) _buildSurface(context),
        ],
      ),
    );
  }

  Widget _buildTextBubble(BuildContext context, bool isUser) {
    final String text = switch (message) {
      UserMessage(:final text) => text,
      ModelMessage(:final text) => text,
      _ => '',
    };

    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
      decoration: BoxDecoration(
        color: isUser ? Colors.blueAccent : Colors.white12,
        borderRadius: BorderRadius.circular(20).copyWith(
          bottomRight: isUser ? const Radius.circular(0) : null,
          bottomLeft: !isUser ? const Radius.circular(0) : null,
        ),
        boxShadow: [
          if (isUser)
            BoxShadow(
              color: Colors.blueAccent.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: MarkdownBody(data: text),
    );
  }

  Widget _buildSurface(BuildContext context) {
    if (message is! SurfaceAddedMessage) return const SizedBox.shrink();

    final surfaceId = (message as SurfaceAddedMessage).surfaceId;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Surface(surfaceContext: surfaceController.contextFor(surfaceId)),
    );
  }
}
