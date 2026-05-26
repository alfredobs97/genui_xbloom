import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genkit/genkit.dart' as gk;
import 'package:genkit_google_genai/genkit_google_genai.dart';
import 'package:genui_xbloom/entities/entities.dart';
import 'package:genui_xbloom/genui/transports/genkit_adapter_transport.dart';
import 'package:genui_xbloom/genui/xbloom_genui.dart';
import '../bloc/bloc.dart';

/// Orchestrates the relationship between the physical machine state and the GenUI AI agent.
class XBloomDiagnosticOrchestrator {
  final MachineCubit cubit;
  final DiagnosticCubit diagnosticCubit;
  late final Conversation conversation;
  late final SurfaceController surfaceController;
  late final GenkitTransportAdapter transport;
  StreamSubscription<MachineState>? _stateSubscription;

  final gk.Genkit ai;

  // Expose messages for the UI
  final ValueNotifier<List<Message>> messages = ValueNotifier([]);

  XBloomDiagnosticOrchestrator({required this.cubit, required String apiKey})
    : diagnosticCubit = DiagnosticCubit(),
      ai = gk.Genkit(plugins: [googleAI(apiKey: apiKey)]) {
    dev.log('Initializing XBloomDiagnosticOrchestrator', name: 'GenUI.Orchestrator');
    surfaceController = SurfaceController(
      catalogs: [getDiagnosticCatalog(diagnosticCubit: diagnosticCubit)],
    );

    transport = GenkitTransportAdapter(ai: ai, diagnosticCubit: diagnosticCubit);

    conversation = Conversation(controller: surfaceController, transport: transport);

    _initListener();
  }

  void _initListener() {
    // Listener for UI updates
    // This will listen the conversation received from the agent
    // To render the content in the UI that can be a surface for GenUI or
    // a plain text message from the agent
    conversation.events.listen((event) {
      dev.log('Received conversation event: ${event.runtimeType}', name: 'GenUI.Orchestrator');
      switch (event) {
        case ConversationSurfaceAdded(:final surfaceId):
          dev.log('Surface added event: $surfaceId', name: 'GenUI.Orchestrator');
          final bool isSurfaceAlreadyCreated = messages.value.whereType<SurfaceAddedMessage>().any(
            (m) => m.surfaceId == surfaceId,
          );
          if (!isSurfaceAlreadyCreated) {
            messages.value = [...messages.value, SurfaceAddedMessage(surfaceId: surfaceId)];
          }
        case ConversationContentReceived(:final text):
          // todo we need to refactor this to make clearer
          dev.log('Content received: $text', name: 'GenUI.Orchestrator');

          final list = List<Message>.from(messages.value);
          if (list.lastOrNull case ModelMessage last) {
            list[list.length - 1] = ModelMessage(text: '${last.text} $text');
            messages.value = list;
          } else {
            messages.value = [...list, ModelMessage(text: text)];
          }
        default:
          debugPrint('Orchestrator received unknown event type: ${event.runtimeType}');
      }
    });
  }

  void dispose() {
    _stateSubscription?.cancel();
    messages.dispose();
  }
}
