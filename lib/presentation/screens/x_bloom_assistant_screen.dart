import 'package:flutter/material.dart';
import '../widgets/widgets.dart';
import '../../genui/xbloom_genui.dart';

/// A dedicated screen for the xBloom AI Assistant.
class XBloomAssistantScreen extends StatelessWidget {
  final XBloomDiagnosticOrchestrator orchestrator;

  const XBloomAssistantScreen({
    super.key,
    required this.orchestrator,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text(
          'AI ASSISTANT',
          style: TextStyle(
            letterSpacing: 2,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: XBloomAssistantChat(orchestrator: orchestrator),
      ),
    );
  }
}
