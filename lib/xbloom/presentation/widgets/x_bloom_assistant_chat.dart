import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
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
          duration: const Duration(milliseconds: 300),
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const _ChatHeader(),
          Expanded(
            child: _MessageListView(
              orchestrator: widget.orchestrator,
              scrollController: _scrollController,
            ),
          ),
          _ChatInput(
            controller: _inputController,
            onSubmitted: _handleUserInput,
          ),
        ],
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome, color: Colors.blueAccent, size: 20),
          SizedBox(width: 8),
          Text(
            'xBloom Assistant',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Spacer(),
          Icon(Icons.history, color: Colors.white24, size: 20),
        ],
      ),
    );
  }
}

class _MessageListView extends StatelessWidget {
  const _MessageListView({
    required this.orchestrator,
    required this.scrollController,
  });

  final XBloomDiagnosticOrchestrator orchestrator;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        orchestrator.messages,
        orchestrator.conversation.state,
      ]),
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
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.chat_bubble_outline, color: Colors.white10, size: 48),
          SizedBox(height: 16),
          Text(
            'How can I help you today?',
            style: TextStyle(color: Colors.white24),
          ),
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Thinking',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withOpacity(0.1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  const _ChatInput({
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Message xBloom Assistant...',
                hintStyle: const TextStyle(color: Colors.white24),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white10,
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
      color: Colors.blueAccent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
      ),
    );
  }
}
