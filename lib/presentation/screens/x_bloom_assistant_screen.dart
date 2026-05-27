import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
      backgroundColor: const Color(0xFF070708),
      appBar: AppBar(
        title: Text(
          'AI ASSISTANT',
          style: GoogleFonts.outfit(
            letterSpacing: 2,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A0A0C),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white60),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: XBloomAssistantChat(orchestrator: orchestrator),
      ),
    );
  }
}
