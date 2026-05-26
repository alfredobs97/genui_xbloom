import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:genui/genui.dart';
import 'package:genui_xbloom/entities/entities.dart';
import 'package:json_schema_builder/json_schema_builder.dart' as s;
import '../../bloc/bloc.dart';

/// This is very important to include in the catalog, otherwise the model will hallucinate
/// With the catalogId and the genUI will fail
const String catalogId = 'diagnostic_catalog';

/// Returns a specialized diagnostic catalog for hardware troubleshooting.
Catalog getDiagnosticCatalog({required DiagnosticCubit diagnosticCubit}) {
  return BasicCatalogItems.asCatalog()
      .copyWith(
        catalogId: catalogId,
        systemPromptFragments: [
          '''
    When user needs help with the device, use catalog components.
    If you want to use one widget of this catalog, use $catalogId
    Use the following components: 
    - diagnostic_step if the user mentions any problem with the diagnostic, or anything related to diagnostic.
    - sensor_monitor if the user mentions any problem with the sensor, or anything related to sensor.
    - grinder_jam_resolver if the user mentions any problem with the grinder, or anything related to grinder.
    ''',
        ],
        newItems: [
          // 1. Diagnostic Step
          CatalogItem(
            name: 'diagnostic_step',
            dataSchema: s.S.object(
              properties: {
                'step_number': s.S.integer(description: 'The sequence number of this step'),
                'instruction': s.S.string(description: 'Troubleshooting instruction text'),
                'action_button_text': s.S.string(description: 'Label for the interactive button'),
                'action_type': s.S.string(
                  description:
                      'Type of hardware action to execute, choose one from here: ${DiagnosticActions.values.map((e) => e.name).join(', ')}',
                ),
                'question': s.S.string(description: 'Follow-up question after instruction'),
                'options': s.S.list(
                  items: s.S.string(),
                  description: 'Response options for the user',
                ),
              },
              required: ['step_number', 'instruction', 'question', 'options'],
            ),
            widgetBuilder: (itemContext) {
              dev.log(
                'Building diagnostic_step widget with data: ${itemContext.data}',
                name: 'GenUI.Catalog',
              );
              final data = itemContext.data as Map<String, dynamic>;
              final options = (data['options'] as List).cast<String>();

              String? selectedOption;
              bool actionCompleted = false;

              return StatefulBuilder(
                builder: (context, setState) {
                  return BlocBuilder<DiagnosticCubit, DiagnosticState>(
                    bloc: diagnosticCubit,
                    builder: (context, state) {
                      final isLoading = state.isDiagnosticRunning;
                      final latestResult = state.lastResult;

                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${data['step_number']}',
                                      style: const TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'HARDWARE DIAGNOSTIC',
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Instruction
                            Text(
                              data['instruction'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            // Optional Action Button
                            if (data['action_button_text'] != null) ...[
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: isLoading || actionCompleted
                                      ? null
                                      : () async {
                                          final actionType = data['action_type'] as String?;
                                          final action = DiagnosticActions.fromString(actionType!);

                                          switch (action) {
                                            case DiagnosticActions.motorTest:
                                              await diagnosticCubit.testMotor();
                                              break;
                                            case DiagnosticActions.reverseMotor:
                                              await diagnosticCubit.runReverseMotor();
                                              break;
                                            case DiagnosticActions.brewTest:
                                              await diagnosticCubit.testBrewer();
                                              break;
                                            case DiagnosticActions.forceCoarse:
                                              await diagnosticCubit.setGrinderToMaxCoarser();
                                              break;
                                          }

                                          if (context.mounted) {
                                            setState(() {
                                              actionCompleted = true;
                                            });
                                          }
                                        },
                                  icon: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white70,
                                          ),
                                        )
                                      : Icon(
                                          actionCompleted
                                              ? Icons.check_circle_rounded
                                              : Icons.play_arrow_rounded,
                                        ),
                                  label: Text(
                                    isLoading
                                        ? 'RUNNING...'
                                        : actionCompleted
                                        ? 'ACTION COMPLETED'
                                        : data['action_button_text'] as String,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: actionCompleted
                                        ? Colors.green.withValues(alpha: 0.2)
                                        : Colors.blueAccent,
                                    foregroundColor: actionCompleted
                                        ? Colors.greenAccent
                                        : Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            // Machine Response (via BlocBuilder state)
                            if (actionCompleted && latestResult != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.greenAccent.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.terminal_rounded,
                                          color: Colors.greenAccent,
                                          size: 14,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'MACHINE RESPONSE',
                                          style: TextStyle(
                                            color: Colors.greenAccent,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      latestResult.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontFamily: 'monospace',
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Divider(color: Colors.white10),
                            ),

                            // Question
                            Text(
                              data['question'] as String,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Options
                            ...options.map((option) {
                              final isSelected = selectedOption == option;
                              final anySelected = selectedOption != null;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: anySelected
                                        ? null
                                        : () {
                                            setState(() {
                                              selectedOption = option;
                                            });
                                            itemContext.dispatchEvent(
                                              UserActionEvent(
                                                name: 'diagnostic_observation_reported',
                                                sourceComponentId: itemContext.id,
                                                context: {
                                                  'step': data['step_number'],
                                                  'observation': option,
                                                  'telemetry': latestResult?.toString(),
                                                },
                                              ),
                                            );
                                          },
                                    style: OutlinedButton.styleFrom(
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.all(16),
                                      side: BorderSide(
                                        color: isSelected ? Colors.blueAccent : Colors.white10,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      backgroundColor: isSelected
                                          ? Colors.blueAccent.withValues(alpha: 0.1)
                                          : Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            option,
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : Colors.white60,
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: Colors.blueAccent,
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),

          // 2. Sensor Monitor
          CatalogItem(
            name: 'sensor_monitor',
            dataSchema: s.S.object(
              properties: {'sensor_name': s.S.string(description: 'Name of the sensor to monitor')},
              required: ['sensor_name'],
            ),
            widgetBuilder: (itemContext) {
              dev.log(
                'Building sensor_monitor widget with data: ${itemContext.data}',
                name: 'GenUI.Catalog',
              );
              final data = itemContext.data as Map<String, dynamic>;
              return BlocBuilder<DiagnosticCubit, DiagnosticState>(
                bloc: diagnosticCubit,
                builder: (context, state) {
                  final isOk = state.isDripperDocked;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Row(
                      children: [
                        _PulsingDot(color: isOk ? Colors.greenAccent : Colors.redAccent),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['sensor_name'] as String,
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                              Text(
                                isOk ? 'STATUS: NOMINAL' : 'STATUS: ERROR / MISALIGNED',
                                style: TextStyle(
                                  color: isOk ? Colors.white : Colors.redAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),

          // 3. Grinder Jam Resolver
          CatalogItem(
            name: 'grinder_jam_resolver',
            dataSchema: s.S.object(
              properties: {'warning_message': s.S.string(description: 'Jam warning details')},
              required: ['warning_message'],
            ),
            widgetBuilder: (itemContext) {
              dev.log(
                'Building grinder_jam_resolver widget with data: ${itemContext.data}',
                name: 'GenUI.Catalog',
              );
              final data = itemContext.data as Map<String, dynamic>;

              bool forceCoarseCompleted = false;
              bool reverseMotorCompleted = false;

              return StatefulBuilder(
                builder: (context, setState) {
                  return BlocBuilder<DiagnosticCubit, DiagnosticState>(
                    bloc: diagnosticCubit,
                    builder: (context, state) {
                      final isLoading = state.isDiagnosticRunning;
                      final latestResult = state.lastResult;

                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.redAccent.withValues(alpha: 0.15),
                              const Color(0xFF1E1E1E),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.report_problem_rounded,
                                  color: Colors.redAccent,
                                  size: 28,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'GRINDER JAM DETECTED',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              data['warning_message'] as String,
                              style: const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'RECOVERY ACTIONS',
                              style: TextStyle(
                                color: Colors.white24,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: isLoading || forceCoarseCompleted
                                  ? null
                                  : () async {
                                      await diagnosticCubit.setGrinderToMaxCoarser();
                                      if (context.mounted) {
                                        setState(() {
                                          forceCoarseCompleted = true;
                                        });
                                      }
                                    },
                              icon: Icon(
                                forceCoarseCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.settings_backup_restore,
                              ),
                              label: Text(
                                forceCoarseCompleted
                                    ? 'MAX COARSE APPLIED'
                                    : 'FORCE MAX COARSE (80)',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: forceCoarseCompleted
                                    ? Colors.green.withValues(alpha: 0.2)
                                    : Colors.white10,
                                foregroundColor: forceCoarseCompleted
                                    ? Colors.greenAccent
                                    : Colors.white,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: isLoading || reverseMotorCompleted
                                  ? null
                                  : () async {
                                      await diagnosticCubit.runReverseMotor();
                                      if (context.mounted) {
                                        setState(() {
                                          reverseMotorCompleted = true;
                                        });
                                      }
                                    },
                              icon: isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.redAccent,
                                      ),
                                    )
                                  : Icon(
                                      reverseMotorCompleted
                                          ? Icons.check_circle_rounded
                                          : Icons.history,
                                    ),
                              label: Text(
                                isLoading
                                    ? 'RUNNING...'
                                    : reverseMotorCompleted
                                    ? 'REVERSE MOTOR COMPLETED'
                                    : 'RUN REVERSE MOTOR',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: reverseMotorCompleted
                                    ? Colors.green.withValues(alpha: 0.2)
                                    : Colors.white10,
                                foregroundColor: reverseMotorCompleted
                                    ? Colors.greenAccent
                                    : Colors.white,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                            ),
                            if (latestResult != null &&
                                (forceCoarseCompleted || reverseMotorCompleted)) ...[
                              const SizedBox(height: 16),
                              Text(
                                'Telemetry: ${latestResult.toString()}',
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      )
      .copyWithout(
        itemsToRemove: [
          BasicCatalogItems.video,
          BasicCatalogItems.audioPlayer,
          BasicCatalogItems.dateTimeInput,
          BasicCatalogItems.image,
        ],
      );
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(color: widget.color.withValues(alpha: 0.6), blurRadius: 8, spreadRadius: 2),
          ],
        ),
      ),
    );
  }
}
