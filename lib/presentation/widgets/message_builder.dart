import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:genui/genui.dart';
import 'package:genui_xbloom/entities/entities.dart';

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
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
      decoration: BoxDecoration(
        color: isUser ? const Color(0xFFDE9E36) : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16).copyWith(
          bottomRight: isUser ? const Radius.circular(2) : null,
          bottomLeft: !isUser ? const Radius.circular(2) : null,
        ),
        border: Border.all(
          color: isUser 
              ? const Color(0xFFDE9E36).withOpacity(0.2)
              : Colors.white.withOpacity(0.03),
        ),
        boxShadow: [
          if (isUser)
            BoxShadow(
              color: const Color(0xFFDE9E36).withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: MarkdownBody(
        data: text,
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
          p: GoogleFonts.outfit(
            color: isUser ? Colors.black : Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: isUser ? FontWeight.w600 : FontWeight.w400,
            height: 1.4,
          ),
          strong: GoogleFonts.outfit(
            color: isUser ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
          code: GoogleFonts.shareTechMono(
            backgroundColor: isUser ? Colors.black.withOpacity(0.1) : Colors.black26,
            color: isUser ? Colors.black : const Color(0xFFDE9E36),
          ),
        ),
      ),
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
