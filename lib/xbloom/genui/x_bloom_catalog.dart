import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart' as s;
import '../bloc/bloc.dart';

/// Returns the Generative UI Catalog for xBloom Studio.
Catalog getXBloomCatalog(BuildContext context) {
  return Catalog(
    [
      // 1. Grind Calibrator
      CatalogItem(
        name: 'grind_calibrator',
        dataSchema: s.S.object(
          properties: {
            'min': s.S.integer(description: 'Minimum grind size'),
            'max': s.S.integer(description: 'Maximum grind size'),
            'current': s.S.integer(description: 'Current grind size'),
          },
          required: ['min', 'max', 'current'],
        ),
        widgetBuilder: (itemContext) {
          dev.log('Building grind_calibrator widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
          final data = itemContext.data as Map<String, dynamic>;
          final min = (data['min'] as num).toDouble();
          final max = (data['max'] as num).toDouble();
          final current = (data['current'] as num).toDouble();

          return StatefulBuilder(
            builder: (context, setState) {
              double localValue = current;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('GRIND CALIBRATOR',
                      style: TextStyle(
                          color: Colors.orangeAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 10)),
                  Slider(
                    value: localValue,
                    min: min,
                    max: max,
                    onChanged: (v) => setState(() => localValue = v),
                    onChangeEnd: (v) => context.read<XBloomCubit>().updateGrindSize(v.toInt()),
                  ),
                ],
              );
            },
          );
        },
      ),

      // 2. Pour Selector
      CatalogItem(
        name: 'pour_selector',
        dataSchema: s.S.object(
          properties: {
            'options': s.S.list(
              items: s.S.string(),
              description: 'List of available pour patterns',
            ),
          },
          required: ['options'],
        ),
        widgetBuilder: (itemContext) {
          dev.log('Building pour_selector widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
          final data = itemContext.data as Map<String, dynamic>;
          final options = List<String>.from(data['options']);

          return StatefulBuilder(
            builder: (context, setState) {
              String? selectedPattern;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('POUR PATTERN',
                      style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 10)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: options
                        .map((opt) => ChoiceChip(
                              label: Text(opt),
                              selected: selectedPattern == opt,
                              onSelected: (selected) {
                                setState(() => selectedPattern = opt);
                                context.read<XBloomCubit>().setPourPattern(opt);
                              },
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<XBloomCubit>().startBrewingSimulated(150.0),
                    child: const Text('Start 150g Pour'),
                  ),
                ],
              );
            },
          );
        },
      ),

      // 3. Alignment Alert
      CatalogItem(
        name: 'alignment_alert',
        dataSchema: s.S.object(
          properties: {
            'message': s.S.string(description: 'The warning message to display'),
            'show_resume':
                s.S.boolean(description: 'Whether to show the resume button'),
          },
          required: ['message', 'show_resume'],
        ),
        widgetBuilder: (itemContext) {
          dev.log('Building alignment_alert widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
          final data = itemContext.data as Map<String, dynamic>;
          final message = data['message'] as String;
          final showResume = data['show_resume'] as bool;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.redAccent),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(message,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13))),
                  ],
                ),
                if (showResume) ...[
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<XBloomCubit>().resumeBrewing(),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white),
                    child: const Text('Resume Brewing'),
                  ),
                ],
              ],
            ),
          );
        },
      ),

      // 4. Recipe Success
      CatalogItem(
        name: 'recipe_success',
        dataSchema: s.S.object(
          properties: {
            'title': s.S.string(description: 'Success title'),
            'details': s.S.string(description: 'Success details or next steps'),
          },
          required: ['title', 'details'],
        ),
        widgetBuilder: (itemContext) {
          dev.log('Building recipe_success widget with data: ${itemContext.data}', name: 'GenUI.Catalog');
          final data = itemContext.data as Map<String, dynamic>;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Colors.greenAccent),
                    const SizedBox(width: 12),
                    Text(data['title'] as String,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(data['details'] as String,
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          );
        },
      ),
    ],
  );
}
