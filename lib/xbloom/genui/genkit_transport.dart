import 'package:genkit/genkit.dart' as gk;
import 'package:genkit_google_genai/genkit_google_genai.dart';
import 'package:genui/genui.dart';
import 'package:genui_xbloom/xbloom/genui/diagnostic_orchestrator.dart';

class GenkitTransport extends A2uiTransportAdapter {
  final gk.Genkit ai;
  final List<gk.Message> _history = [];
  final XBloomDiagnosticOrchestrator orchestrator;

  GenkitTransport({required this.ai, required this.orchestrator});

  @override
  Future<void> sendRequest(ChatMessage message) async {
    // First we create a String to acumulate the message,
    // At the end, for the agent, everything is a token = string.

    final String currentMessage = message.parts
        .map((part) {
          if (part.isUiInteractionPart) {
            return part.asUiInteractionPart?.interaction ?? 'No info from interaction';
          }
          if (part is TextPart) {
            return part.text;
          }
          return 'No message supported by the app';
        })
        .join('');

    // We add this message from the user to the history to keep the memory
    // For the agent, it can be an String from the user or a widget from the UI

    _history.add(
      gk.Message(
        role: gk.Role.user,
        content: [gk.TextPart(text: currentMessage)],
      ),
    );

    final responseStream = ai.generateStream(
      model: googleAI.gemini('gemini-flash-latest'),
      messages: _history,
    );

    // Now we need to create two sources to inject the response
    // First one, we will feed the adapter directly from the model response
    // The adapter will handle the rendering and the UX for the user
    // Second, we need to include the message to our [_history]
    // To keep the conversation history

    final fullResponseBufferToHistory = StringBuffer();

    await for (final event in responseStream) {
      if (event.rawChunk.text.isNotEmpty) {
        fullResponseBufferToHistory.write(event.rawChunk.text);
        addChunk(event.rawChunk.text);
      }
    }

    _history.add(
      gk.Message(
        role: gk.Role.model,
        content: [gk.TextPart(text: fullResponseBufferToHistory.toString())],
      ),
    );
  }
}
