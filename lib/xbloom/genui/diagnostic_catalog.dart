import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart' as s;
import '../bloc/bloc.dart';

/// This is very important to include in the catalog, otherwise the model will hallucinate
/// With the catalogId and the genUI will fail
const String catalogId = 'diagnostic_catalog';

/// Returns a specialized diagnostic catalog for hardware troubleshooting.
Catalog getDiagnosticCatalog({required XBloomCubit cubit}) {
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
              },
              required: ['step_number', 'instruction', 'action_button_text'],
            ),
            widgetBuilder: (itemContext) {
              dev.log('Building diagnostic_step widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
              final data = itemContext.data as Map<String, dynamic>;
              return Builder(
                builder: (context) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Colors.blueAccent,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${data['step_number']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'DIAGNOSTIC STEP',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          data['instruction'] as String,
                          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              cubit.runDiagnosticMotorTest();
                              itemContext.dispatchEvent(
                                UserActionEvent(
                                  name: 'diagnostic_action_completed',
                                  sourceComponentId: itemContext.id,
                                  context: {
                                    'step_number': data['step_number'],
                                    'instruction': data['instruction'],
                                  },
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(data['action_button_text'] as String),
                          ),
                        ),
                      ],
                    ),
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
              dev.log('Building sensor_monitor widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
              final data = itemContext.data as Map<String, dynamic>;
              return BlocBuilder<XBloomCubit, XBloomState>(
                bloc: cubit,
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
              dev.log('Building grinder_jam_resolver widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
              final data = itemContext.data as Map<String, dynamic>;
              return Builder(
                builder: (context) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.redAccent.withValues(alpha: 0.15), const Color(0xFF1E1E1E)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.report_problem_rounded, color: Colors.redAccent, size: 28),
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
                          onPressed: () {
                            cubit.updateGrindSize(80);
                            itemContext.dispatchEvent(
                              UserActionEvent(
                                name: 'grinder_force_coarse_applied',
                                sourceComponentId: itemContext.id,
                                context: {'grind_size': 80},
                              ),
                            );
                          },
                          icon: const Icon(Icons.settings_backup_restore),
                          label: const Text('FORCE MAX COARSE (80)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white10,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            cubit.runReverseMotor();
                            itemContext.dispatchEvent(
                              UserActionEvent(
                                name: 'grinder_reverse_motor_executed',
                                sourceComponentId: itemContext.id,
                              ),
                            );
                          },
                          icon: const Icon(Icons.history),
                          label: const Text('RUN REVERSE MOTOR'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white10,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                      ],
                    ),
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
