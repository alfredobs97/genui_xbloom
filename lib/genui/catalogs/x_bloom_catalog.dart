import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart' as s;
import '../../bloc/bloc.dart';

/// Returns the Generative UI Catalog for xBloom Studio.
Catalog getXBloomCatalog(BuildContext context) {
  return Catalog([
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
        dev.log(
          'Building grind_calibrator widget with data: ${itemContext.data}',
          name: 'GenUI.Catalog',
        );
        final data = itemContext.data as Map<String, dynamic>;
        final min = (data['min'] as num).toDouble();
        final max = (data['max'] as num).toDouble();
        final current = (data['current'] as num).toDouble();

        return StatefulBuilder(
          builder: (context, setState) {
            double localValue = current;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GRIND CALIBRATOR (AI OVERRIDE)',
                    style: GoogleFonts.outfit(
                      color: const Color(0xFFDE9E36),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFFDE9E36),
                      inactiveTrackColor: Colors.white.withValues(alpha: 0.06),
                      thumbColor: const Color(0xFFDE9E36),
                      overlayColor: const Color(0xFFDE9E36).withValues(alpha: 0.12),
                      trackHeight: 2,
                    ),
                    child: Slider(
                      value: localValue,
                      min: min,
                      max: max,
                      onChanged: (v) => setState(() => localValue = v),
                      onChangeEnd: (v) => context.read<MachineCubit>().updateGrindSize(v.toInt()),
                    ),
                  ),
                ],
              ),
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
          'options': s.S.list(items: s.S.string(), description: 'List of available pour patterns'),
        },
        required: ['options'],
      ),
      widgetBuilder: (itemContext) {
        dev.log(
          'Building pour_selector widget with data: ${itemContext.data}',
          name: 'GenUI.Catalog',
        );
        final data = itemContext.data as Map<String, dynamic>;
        final options = List<String>.from(data['options']);

        return StatefulBuilder(
          builder: (context, setState) {
            String? selectedPattern;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI RECIPE POUR PATTERN',
                    style: GoogleFonts.outfit(
                      color: const Color(0xFFDE9E36),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: options
                        .map(
                          (opt) => ChoiceChip(
                            label: Text(
                              opt,
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: selectedPattern == opt ? Colors.black : Colors.white70,
                              ),
                            ),
                            selected: selectedPattern == opt,
                            selectedColor: const Color(0xFFDE9E36),
                            backgroundColor: Colors.white.withValues(alpha: 0.03),
                            onSelected: (selected) {
                              setState(() => selectedPattern = opt);
                              context.read<MachineCubit>().setPourPattern(opt);
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => context.read<MachineCubit>().startBrewingSimulated(150.0),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDE9E36),
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: Text(
                      'START 150g POUR PROFILE',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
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
          'show_resume': s.S.boolean(description: 'Whether to show the resume button'),
        },
        required: ['message', 'show_resume'],
      ),
      widgetBuilder: (itemContext) {
        dev.log(
          'Building alignment_alert widget with data: ${itemContext.data}',
          name: 'GenUI.Catalog',
        );
        final data = itemContext.data as Map<String, dynamic>;
        final message = data['message'] as String;
        final showResume = data['show_resume'] as bool;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: GoogleFonts.outfit(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              if (showResume) ...[
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => context.read<MachineCubit>().resumeBrewing(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: Text(
                    'RESUME BREWING PROCESS',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                  ),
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
        dev.log(
          'Building recipe_success widget with data: ${itemContext.data}',
          name: 'GenUI.Catalog',
        );
        final data = itemContext.data as Map<String, dynamic>;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.greenAccent.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    data['title'] as String,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                data['details'] as String,
                style: GoogleFonts.outfit(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        );
      },
    ),
  ]);
}
