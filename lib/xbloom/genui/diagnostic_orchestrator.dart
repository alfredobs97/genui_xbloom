import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genkit/genkit.dart' as gk;
import 'package:genkit_google_genai/genkit_google_genai.dart';
import 'package:genui_xbloom/xbloom/genui/genkit_adapter_transport.dart';
import 'package:genui_xbloom/xbloom/genui/xbloom_genui.dart';
import '../bloc/bloc.dart';

/// Orchestrates the relationship between the physical machine state and the GenUI AI agent.
class XBloomDiagnosticOrchestrator {
  final XBloomCubit cubit;
  late final Conversation conversation;
  late final SurfaceController surfaceController;
  late final GenkitTransportAdapter transport;
  StreamSubscription<XBloomState>? _stateSubscription;

  final gk.Genkit ai;

  // Expose messages for the UI
  final ValueNotifier<List<Message>> messages = ValueNotifier([]);

  XBloomDiagnosticOrchestrator({required this.cubit, required String apiKey})
    : ai = gk.Genkit(plugins: [googleAI(apiKey: apiKey)]) {
    dev.log('Initializing XBloomDiagnosticOrchestrator', name: 'GenUI.Orchestrator');
    surfaceController = SurfaceController(catalogs: [getDiagnosticCatalog(cubit: cubit)]);

    transport = GenkitTransportAdapter(ai: ai, cubit: cubit);

    conversation = Conversation(controller: surfaceController, transport: transport);

    /*     _injectSystemContext('''
You are the xBloom Technical Support AI. Troubleshooting hardware step-by-step.
Ask the user step by step what is happening and help them through the process.
If you need it, use catalog components. 
- grind_calibrator, pour_selector, alignment_alert, recipe_success
- diagnostic_step, sensor_monitor, grinder_jam_resolver
'''); */

    _initListener();
    _setupHardwareSynchronization();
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

  void _setupHardwareSynchronization() {
    /*  _stateSubscription = cubit.stream.listen((state) {
      if (state.ledStatus == 'error_misaligned') {
        _injectSystemContext("[System Alert]: Magnetic dripper lost alignment.");
      }
      if (state.isDripperDocked &&
          state.ledStatus != 'error_misaligned' &&
          cubit.state.ledStatus == 'error_misaligned') {
        _injectSystemContext("[System Status]: Sensor reports dripper is now SECURELY ALIGNED.");
      }
    }); */
  }

  /* void _injectSystemContext(String context) {
    conversation.sendRequest(ChatMessage.system(context));
  } */

  void dispose() {
    _stateSubscription?.cancel();
    messages.dispose();
  }
}
