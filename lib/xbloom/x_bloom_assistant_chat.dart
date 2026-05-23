import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'x_bloom_cubit.dart';
import 'x_bloom_state.dart';

/// Represents a message in the xBloom AI Assistant chat.
class ChatMessage {
  final String? text;
  final Map<String, dynamic>? uiData;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    this.text,
    this.uiData,
    required this.isUser,
  }) : timestamp = DateTime.now();
}

/// A context-aware AI chat assistant for the xBloom Studio.
class XBloomAssistantChat extends StatefulWidget {
  const XBloomAssistantChat({super.key});

  @override
  State<XBloomAssistantChat> createState() => _XBloomAssistantChatState();
}

class _XBloomAssistantChatState extends State<XBloomAssistantChat> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _addMessage(ChatMessage(
      text: "Hello! I'm your xBloom Assistant. How can I help you with your brew today?",
      isUser: false,
    ));
  }

  void _addMessage(ChatMessage message) {
    setState(() {
      _messages.add(message);
    });
    // Auto-scroll to bottom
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
    _addMessage(ChatMessage(text: text, isUser: true));
    _simulateAIResponse(text);
  }

  void _simulateAIResponse(String userInput) {
    final input = userInput.toLowerCase();
    
    // Artificial delay for realism
    Future.delayed(const Duration(seconds: 1), () {
      if (input.contains('fast') || input.contains('watery')) {
        _addMessage(ChatMessage(
          text: "It sounds like your extraction was a bit low. I recommend adjusting your grind size and verifying your pour pattern.",
          isUser: false,
        ));
        
        _addMessage(ChatMessage(
          uiData: {
            "type": "grind_calibrator",
            "data": {
              "suggestion": "Try a finer grind to slow down extraction.",
              "recommendedSize": 25,
            }
          },
          isUser: false,
        ));

        _addMessage(ChatMessage(
          uiData: {
            "type": "pour_selector",
            "data": {
              "patterns": ["Spiral", "Pulse", "Center"],
            }
          },
          isUser: false,
        ));
      } else {
        _addMessage(ChatMessage(
          text: "I'm monitoring your xBloom Studio. Let me know if you need any adjustments!",
          isUser: false,
        ));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<XBloomCubit, XBloomState>(
      listenWhen: (previous, current) => previous.ledStatus != current.ledStatus,
      listener: (context, state) {
        if (state.ledStatus == 'error_misaligned') {
          _addMessage(ChatMessage(
            uiData: {
              "type": "alignment_alert",
              "data": {
                "message": "Hardware Alert: The dripper seems misaligned. Please ensure it's securely docked to continue brewing.",
              }
            },
            isUser: false,
          ));
        } else if (state.ledStatus == 'success') {
          _addMessage(ChatMessage(
            uiData: {
              "type": "recipe_success",
              "data": {
                "weight": state.currentWeight,
                "message": "Brew complete! The flavor profile should be optimal. Would you like to save this as 'Golden Morning'?",
              }
            },
            isUser: false,
          ));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            // Message List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.size,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _ChatBubble(message: msg);
                },
              ),
            ),
            
            // Input Field
            _ChatInput(
              controller: _inputController,
              onSubmitted: _handleUserInput,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment:
            message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (message.text != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.blueAccent : Colors.white12,
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: message.isUser ? const Radius.circular(0) : null,
                  bottomLeft: !message.isUser ? const Radius.circular(0) : null,
                ),
              ),
              child: Text(
                message.text!,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          if (message.uiData != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: DynamicGenUIParser(data: message.uiData!),
            ),
        ],
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmitted;

  const _ChatInput({
    required this.controller,
    required this.onSubmitted,
  });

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
          IconButton(
            onPressed: onSubmitted,
            icon: const Icon(Icons.send_rounded, color: Colors.blueAccent),
          ),
        ],
      ),
    );
  }
}

/// Parser that converts JSON UI data into interactive Flutter widgets.
class DynamicGenUIParser extends StatelessWidget {
  final Map<String, dynamic> data;
  const DynamicGenUIParser({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final type = data['type'] as String;
    final payload = data['data'] as Map<String, dynamic>;

    switch (type) {
      case 'grind_calibrator':
        return _GrindCalibrator(
          suggestion: payload['suggestion'],
          recommended: payload['recommendedSize'],
        );
      case 'pour_selector':
        return _PourSelector(patterns: List<String>.from(payload['patterns']));
      case 'alignment_alert':
        return _AlignmentAlert(message: payload['message']);
      case 'recipe_success':
        return _RecipeSuccess(
          message: payload['message'],
          weight: (payload['weight'] as num).toDouble(),
        );
      default:
        return Text('Unknown component: $type', style: const TextStyle(color: Colors.red));
    }
  }
}

// --- Dynamic Components ---

class _GrindCalibrator extends StatelessWidget {
  final String suggestion;
  final int recommended;
  const _GrindCalibrator({required this.suggestion, required this.recommended});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune, color: Colors.orangeAccent, size: 16),
              SizedBox(width: 8),
              Text('GRIND CALIBRATOR', style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 12),
          Text(suggestion, style: const TextStyle(color: Colors.white, fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white10,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => context.read<XBloomCubit>().updateGrindSize(recommended),
            child: Text('Apply Recommendation: $recommended'),
          ),
        ],
      ),
    );
  }
}

class _PourSelector extends StatelessWidget {
  final List<String> patterns;
  const _PourSelector({required this.patterns});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.water_drop, color: Colors.blueAccent, size: 16),
              SizedBox(width: 8),
              Text('POUR PATTERN', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: patterns.map((p) => ActionChip(
              label: Text(p),
              onPressed: () => context.read<XBloomCubit>().setPourPattern(p),
              backgroundColor: Colors.white10,
              labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _AlignmentAlert extends StatelessWidget {
  final String message;
  const _AlignmentAlert({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13))),
        ],
      ),
    );
  }
}

class _RecipeSuccess extends StatelessWidget {
  final String message;
  final double weight;
  const _RecipeSuccess({required this.message, required this.weight});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.greenAccent),
              const SizedBox(width: 12),
              Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13))),
            ],
          ),
          const SizedBox(height: 12),
          Text('${weight.toStringAsFixed(1)}g Brewed', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
extension ListX on List {
  int get size => length;
}
