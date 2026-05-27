import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:genui/genui.dart';
import 'package:genui_xbloom/entities/entities.dart';
import '../../genui/xbloom_genui.dart';
import 'message_builder.dart';

/// A context-aware AI chat assistant for the xBloom Studio.
/// Adheres to expert Flutter architectural patterns: composition,
/// clean state management, and specialized private widgets.
class XBloomAssistantChat extends StatefulWidget {
  const XBloomAssistantChat({super.key, required this.orchestrator});

  final XBloomDiagnosticOrchestrator orchestrator;

  @override
  State<XBloomAssistantChat> createState() => _XBloomAssistantChatState();
}

class _XBloomAssistantChatState extends State<XBloomAssistantChat> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.orchestrator.messages.addListener(_scrollToBottom);
    widget.orchestrator.conversation.state.addListener(_scrollToBottom);
  }

  @override
  void dispose() {
    widget.orchestrator.messages.removeListener(_scrollToBottom);
    widget.orchestrator.conversation.state.removeListener(_scrollToBottom);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleUserInput() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    _inputController.clear();
    widget.orchestrator.conversation.sendRequest(ChatMessage.user(text));

    // Optimistically add user message to the UI
    widget.orchestrator.messages.value = [
      ...widget.orchestrator.messages.value,
      UserMessage(text: text),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _MessageListView(
            orchestrator: widget.orchestrator,
            scrollController: _scrollController,
          ),
        ),
        _ChatInput(controller: _inputController, onSubmitted: _handleUserInput),
      ],
    );
  }
}

class _MessageListView extends StatelessWidget {
  const _MessageListView({required this.orchestrator, required this.scrollController});

  final XBloomDiagnosticOrchestrator orchestrator;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([orchestrator.messages, orchestrator.conversation.state]),
      builder: (context, _) {
        final messages = orchestrator.messages.value;
        final isThinking = orchestrator.conversation.state.value.isWaiting;

        if (messages.isEmpty && !isThinking) {
          return const _EmptyStatePlaceholder();
        }

        final itemCount = messages.length + (isThinking ? 1 : 0);

        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index == messages.length) {
              return const _ThinkingIndicator();
            }
            return MessageBuilder(
              message: messages[index],
              surfaceController: orchestrator.surfaceController,
            );
          },
        );
      },
    );
  }
}

class _EmptyStatePlaceholder extends StatelessWidget {
  const _EmptyStatePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, color: Colors.white.withOpacity(0.04), size: 44),
            const SizedBox(height: 12),
            Text(
              'How can I help you extract or diagnose today?',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                color: Colors.white24,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThinkingIndicator extends StatelessWidget {
  const _ThinkingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(14),
            bottomRight: Radius.circular(14),
          ),
          border: Border.all(color: Colors.white.withOpacity(0.02)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Copilot is analyzing',
              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFDE9E36).withOpacity(0.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  const _ChatInput({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0C),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.04))),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Message xBloom Assistant...',
                hintStyle: GoogleFonts.outfit(color: Colors.white24, fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.02),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
          const SizedBox(width: 8),
          _SendButton(onPressed: onSubmitted),
        ],
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFDE9E36),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(Icons.send_rounded, color: Colors.black, size: 18),
      ),
    );
  }
}
