import 'dart:developer' as dev;
import 'package:flutter/cupertino.dart';
import 'package:genkit/genkit.dart' as gk;
import 'package:genkit_google_genai/genkit_google_genai.dart';
import 'package:genui/genui.dart';
import 'package:genui_xbloom/bloc/bloc.dart';
import 'package:genui_xbloom/genui/catalogs/diagnostic_catalog.dart';

/// A different implementation of the transport using the Adapter Pattern
/// Instead of using composition
class GenkitTransportAdapter implements Transport {
  final gk.Genkit ai;
  final DiagnosticCubit diagnosticCubit;
  late final List<gk.Message> _history;
  final _adapter = A2uiTransportAdapter();

  GenkitTransportAdapter({required this.ai, required this.diagnosticCubit}) {
    final systemPrompt = PromptBuilder.chat(
      catalog: getDiagnosticCatalog(diagnosticCubit: diagnosticCubit),
      systemPromptFragments: [
        '''You are the xBloom Technical Support AI. Troubleshooting hardware step-by-step.
Ask the user step by step what is happening and help them through the process.'
''',
        PromptFragments.acknowledgeUser(),
        PromptFragments.uiGenerationRestriction(prefix: PromptBuilder.defaultImportancePrefix),
      ],
    ).systemPromptJoined();

    _history = [
      gk.Message(
        role: gk.Role.system,
        content: [gk.TextPart(text: systemPrompt)],
      ),
    ];
  }

  @override
  Stream<A2uiMessage> get incomingMessages => _adapter.incomingMessages;

  @override
  Stream<String> get incomingText => _adapter.incomingText;

  @override
  void dispose() => _adapter.dispose();

  /// This is the method to wire the Genkit Agent with the UI
  /// Made by Alfredo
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

    dev.log('Sending request to AI: $currentMessage', name: 'GenUI.Transport');

    // We add this message from the user to the history to keep the memory
    // For the agent, it can be an String from the user or a widget from the UI

    _history.add(
      gk.Message(
        role: gk.Role.user,
        content: [gk.TextPart(text: currentMessage)],
      ),
    );

    try {
      dev.log('Starting AI generation stream...', name: 'GenUI.Transport');
      final stream = ai.generateStream(
        //model: googleAI.gemini('gemini-3-flash-preview'),
        model: googleAI.gemini('gemini-flash-latest'),
        messages: _history,
      );
      // Now we need to create two sources to inject the response
      // First one, we will feed the adapter directly from the model response
      // The adapter will handle the rendering and the UX for the user
      // Second, we need to include the message to our [_history]
      // To keep the conversation history

      final fullResponseBufferToHistory = StringBuffer();

      await for (final event in stream) {
        if (event.rawChunk.text.isNotEmpty) {
          dev.log('Received chunk: ${event.rawChunk.text}', name: 'GenUI.Transport');
          fullResponseBufferToHistory.write(event.rawChunk.text);
          _adapter.addChunk(event.rawChunk.text);
        }
      }

      final fullResponse = fullResponseBufferToHistory.toString();
      dev.log('Full AI response received: $fullResponse', name: 'GenUI.Transport');

      _history.add(
        gk.Message(
          role: gk.Role.model,
          content: [gk.TextPart(text: fullResponse)],
        ),
      );
    } catch (e) {
      dev.log('Error sending request to the model: $e', name: 'GenUI.Transport', error: e);
      debugPrint('Error sending request to the model: $e');
    }
  }
}
