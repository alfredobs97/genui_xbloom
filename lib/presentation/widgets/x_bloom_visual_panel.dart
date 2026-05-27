import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/bloc.dart';

enum _DotIconType { grinder, brewer, scale }

/// An ultra-premium, high-fidelity replica of the xBloom Studio visual control app.
/// Incorporates a machine display with a custom arch backdrop, mode selection (Grinder, Brewer, Scale)
/// styled exactly like the official app screenshot, a circular CustomPainter grind dial,
/// a live extraction graph, and responsive glassmorphic telemetry HUDs.
class XBloomVisualPanel extends StatefulWidget {
  const XBloomVisualPanel({super.key});

  @override
  State<XBloomVisualPanel> createState() => _XBloomVisualPanelState();
}

class _XBloomVisualPanelState extends State<XBloomVisualPanel> {
  String _selectedMode = 'brewer'; // 'grinder', 'brewer', 'scale'

  Widget _buildModeButton(
    String label,
    String modeCode,
    Color activeColor,
    Color activeBg,
    _DotIconType iconType,
  ) {
    final bool isActive = _selectedMode == modeCode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMode = modeCode;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        height: 105,
        decoration: BoxDecoration(
          color: isActive ? activeBg : const Color(0xFF151517),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? activeColor.withOpacity(0.3) : Colors.white.withOpacity(0.03),
            width: isActive ? 1.5 : 1.0,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(32, 32),
              painter: _DotIconPainter(
                type: iconType,
                color: isActive ? activeColor : Colors.white24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: isActive ? activeColor : Colors.white38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MachineCubit, MachineState>(
      builder: (context, state) {
        return Column(
          children: [
            // 1. Machine Display with Custom Arch Backdrop (3D pop-out style)
            Container(
              width: double.infinity,
              height: 250,
              color: Colors.transparent, // Fully transparent outer container
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none, // Allow 3D overflow
                children: [
                  // Beautiful arched dome background in the center
                  Positioned(
                    bottom: 10,
                    child: Container(
                      width: 220,
                      height: 170,
                      decoration: BoxDecoration(
                        color: const Color(0xFF111113),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(110),
                        ),
                        border: Border.all(color: Colors.white.withOpacity(0.025)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Spotlight gradient glow on the arch
                  Positioned(
                    bottom: 10,
                    child: Container(
                      width: 220,
                      height: 170,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(110),
                        ),
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 0.8,
                          colors: [
                            const Color(0xFFDE9E36).withOpacity(0.045),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // xBloom Machine Render (popping out in 3D, taller than the arch!)
                  Positioned(
                    bottom: 0,
                    child: Image.network(
                      'https://www.shub.coffee/cdn/shop/files/CC76BDEA-66E4-4A28-A060-F945C3E2D844.png?v=1776873449',
                      fit: BoxFit.contain,
                      height: 240, // Height is 240, popping out past the 170 height arch!
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          height: 240,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFDE9E36),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.coffee_maker_rounded,
                        size: 90,
                        color: Colors.white30,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. Row of Large Premium Mode Buttons (matching screenshot)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildModeButton(
                  'Grinder',
                  'grinder',
                  const Color(0xFFDE9E36), // Gold/Amber
                  const Color(0xFF231E17),
                  _DotIconType.grinder,
                ),
                _buildModeButton(
                  'Brewer',
                  'brewer',
                  const Color(0xFF7A8CDD), // Slate Blue
                  const Color(0xFF1B1D28),
                  _DotIconType.brewer,
                ),
                _buildModeButton(
                  'Scale',
                  'scale',
                  const Color(0xFF53A682), // Emerald Teal
                  const Color(0xFF16201B),
                  _DotIconType.scale,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Dynamic Mode Content Panel
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF111113),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.04)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StatusIndicator(status: state.ledStatus),
                  const SizedBox(height: 24),

                  if (_selectedMode == 'grinder') ...[
                    // --- GRINDER MODE ---
                    _CircularGrindDial(currentGrind: state.grindSize),
                    const SizedBox(height: 32),
                    _TelemetrySingleCard(
                      title: 'GRINDER RPM',
                      value: '${state.grinderRpm} RPM',
                      icon: Icons.rotate_right_rounded,
                      isInteractive: state.activeMode != 'autopilot',
                      onDecrement: () => context.read<MachineCubit>().updateGrinderRpm(state.grinderRpm - 10),
                      onIncrement: () => context.read<MachineCubit>().updateGrinderRpm(state.grinderRpm + 10),
                    ),
                  ] else if (_selectedMode == 'brewer') ...[
                    // --- BREWER MODE ---
                    _ScaleHud(
                      current: state.currentWeight,
                      target: state.targetWeight,
                      isBrewing: state.ledStatus == 'brewing',
                    ),
                    const SizedBox(height: 32),
                    _TelemetryHudGrid(state: state),
                    const SizedBox(height: 32),
                    _LiveTelemetryGraph(
                      isBrewing: state.ledStatus == 'brewing',
                      currentFlow: state.flowRate,
                      currentWeight: state.currentWeight,
                    ),
                  ] else if (_selectedMode == 'scale') ...[
                    // --- SCALE MODE ---
                    _ScaleHud(
                      current: state.currentWeight,
                      target: state.targetWeight,
                      isBrewing: state.ledStatus == 'brewing',
                    ),
                    const SizedBox(height: 36),
                    ElevatedButton.icon(
                      onPressed: () => context.read<MachineCubit>().tareScale(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.02),
                        foregroundColor: const Color(0xFFDE9E36),
                        side: BorderSide(color: const Color(0xFFDE9E36).withOpacity(0.3)),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.scale_rounded, size: 18),
                      label: Text(
                        'TARE SCALE',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Custom Painter that renders vector dot matrix icons matching the screenshot
class _DotIconPainter extends CustomPainter {
  final _DotIconType type;
  final Color color;

  const _DotIconPainter({required this.type, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double cx = size.width / 2;
    final double cy = size.height / 2;
    const double radius = 1.8;

    switch (type) {
      case _DotIconType.grinder:
        // Rotated diamond pattern
        // Row 0
        canvas.drawCircle(Offset(cx, cy - 10), radius, paint);
        // Row 1
        canvas.drawCircle(Offset(cx - 5, cy - 5), radius, paint);
        canvas.drawCircle(Offset(cx + 5, cy - 5), radius, paint);
        // Row 2 (middle)
        canvas.drawCircle(Offset(cx - 10, cy), radius, paint);
        canvas.drawCircle(Offset(cx, cy), radius, paint);
        canvas.drawCircle(Offset(cx + 10, cy), radius, paint);
        // Row 3
        canvas.drawCircle(Offset(cx - 5, cy + 5), radius, paint);
        canvas.drawCircle(Offset(cx + 5, cy + 5), radius, paint);
        // Row 4
        canvas.drawCircle(Offset(cx, cy + 10), radius, paint);
        break;

      case _DotIconType.brewer:
        // Showerhead triangle pattern pointing down
        // Row 0
        canvas.drawCircle(Offset(cx - 10, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx - 3.3, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx + 3.3, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx + 10, cy - 8), radius, paint);
        // Row 1
        canvas.drawCircle(Offset(cx - 6.6, cy - 2), radius, paint);
        canvas.drawCircle(Offset(cx, cy - 2), radius, paint);
        canvas.drawCircle(Offset(cx + 6.6, cy - 2), radius, paint);
        // Row 2
        canvas.drawCircle(Offset(cx - 3.3, cy + 4), radius, paint);
        canvas.drawCircle(Offset(cx + 3.3, cy + 4), radius, paint);
        // Row 3
        canvas.drawCircle(Offset(cx, cy + 10), radius, paint);
        break;

      case _DotIconType.scale:
        // Block rectangular matrix shape
        // Row 0
        canvas.drawCircle(Offset(cx - 8, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx - 4, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx + 4, cy - 8), radius, paint);
        canvas.drawCircle(Offset(cx + 8, cy - 8), radius, paint);
        // Row 1
        canvas.drawCircle(Offset(cx - 8, cy - 2), radius, paint);
        canvas.drawCircle(Offset(cx - 4, cy - 2), radius, paint);
        canvas.drawCircle(Offset(cx, cy - 2), radius, paint);
        canvas.drawCircle(Offset(cx + 4, cy - 2), radius, paint);
        canvas.drawCircle(Offset(cx + 8, cy - 2), radius, paint);
        // Row 2
        canvas.drawCircle(Offset(cx - 8, cy + 4), radius, paint);
        canvas.drawCircle(Offset(cx - 4, cy + 4), radius, paint);
        canvas.drawCircle(Offset(cx, cy + 4), radius, paint);
        canvas.drawCircle(Offset(cx + 4, cy + 4), radius, paint);
        canvas.drawCircle(Offset(cx + 8, cy + 4), radius, paint);
        // Row 3
        canvas.drawCircle(Offset(cx - 8, cy + 10), radius, paint);
        canvas.drawCircle(Offset(cx - 4, cy + 10), radius, paint);
        canvas.drawCircle(Offset(cx, cy + 10), radius, paint);
        canvas.drawCircle(Offset(cx + 4, cy + 10), radius, paint);
        canvas.drawCircle(Offset(cx + 8, cy + 10), radius, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _DotIconPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}

class _StatusIndicator extends StatelessWidget {
  final String status;
  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    String label;
    Color glowColor;

    switch (status) {
      case 'brewing':
        label = 'BREWING FILTER COFFEE';
        glowColor = const Color(0xFFDE9E36);
        break;
      case 'error_misaligned':
        label = 'ALIGNMENT ERROR';
        glowColor = Colors.redAccent;
        break;
      case 'success':
        label = 'EXTRACTION COMPLETE';
        glowColor = Colors.greenAccent;
        break;
      case 'idle':
      default:
        label = 'STANDBY';
        glowColor = const Color(0xFFDE9E36).withOpacity(0.5);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: glowColor,
              boxShadow: [
                BoxShadow(
                  color: glowColor.withOpacity(0.8),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white.withOpacity(0.7),
              fontSize: 9,
              letterSpacing: 2.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScaleHud extends StatelessWidget {
  final double current;
  final double target;
  final bool isBrewing;

  const _ScaleHud({
    required this.current,
    required this.target,
    required this.isBrewing,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer Glowing Dial Arc
        SizedBox(
          width: 170,
          height: 170,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: Colors.white.withOpacity(0.03),
            valueColor: const AlwaysStoppedAnimation(Color(0xFFDE9E36)),
          ),
        ),
        
        // Internal Content
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  current.toStringAsFixed(1),
                  style: GoogleFonts.shareTechMono(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: const Color(0xFFDE9E36).withOpacity(0.2),
                        blurRadius: 10,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'g',
                  style: GoogleFonts.outfit(
                    color: Colors.white30,
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'TARGET: ${target.toStringAsFixed(0)}g',
              style: GoogleFonts.outfit(
                color: Colors.white30,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CircularGrindDial extends StatelessWidget {
  final int currentGrind;
  const _CircularGrindDial({required this.currentGrind});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'GRIND SELECTOR',
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.white30,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDE9E36).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _getGrindDescriptor(currentGrind),
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFDE9E36),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Dial Canvas Row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Minus Button
            _buildRoundBtn(context, Icons.remove_rounded, () {
              context.read<MachineCubit>().updateGrindSize(currentGrind - 1);
            }),
            const SizedBox(width: 16),
            
            // Drag-sensitive circular dial
            GestureDetector(
              onHorizontalDragUpdate: (details) {
                if (details.delta.dx > 1.2) {
                  context.read<MachineCubit>().updateGrindSize(currentGrind + 1);
                } else if (details.delta.dx < -1.2) {
                  context.read<MachineCubit>().updateGrindSize(currentGrind - 1);
                }
              },
              child: CustomPaint(
                size: const Size(140, 140),
                painter: _GrindDialPainter(grindSize: currentGrind),
              ),
            ),
            const SizedBox(width: 16),
            
            // Plus Button
            _buildRoundBtn(context, Icons.add_rounded, () {
              context.read<MachineCubit>().updateGrindSize(currentGrind + 1);
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildRoundBtn(BuildContext context, IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        color: Colors.white.withOpacity(0.01),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white70, size: 18),
      ),
    );
  }

  String _getGrindDescriptor(int grind) {
    if (grind <= 15) return 'FINE (FILTER)';
    if (grind <= 35) return 'MEDIUM-FINE (POUR OVER)';
    if (grind <= 55) return 'MEDIUM (DRIP)';
    return 'COARSE (COLD BREW)';
  }
}

class _GrindDialPainter extends CustomPainter {
  final int grindSize;
  const _GrindDialPainter({required this.grindSize});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final basePaint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final activePaint = Paint()
      ..color = const Color(0xFFDE9E36)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final tickPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1.5;

    // Draw background outer arc
    canvas.drawCircle(center, radius - 8, basePaint);

    // Draw tick notches on a circular path
    const int numTicks = 60;
    for (int i = 0; i < numTicks; i++) {
      final angle = (i * 2 * math.pi / numTicks) - (math.pi / 2);
      final outerX = center.dx + (radius - 4) * math.cos(angle);
      final outerY = center.dy + (radius - 4) * math.sin(angle);
      final innerX = center.dx + (radius - 12) * math.cos(angle);
      final innerY = center.dy + (radius - 12) * math.sin(angle);

      final double percent = grindSize / 80.0;
      final int activeTickThreshold = (percent * numTicks).toInt();
      
      if (i <= activeTickThreshold) {
        tickPaint.color = const Color(0xFFDE9E36).withOpacity(0.8);
      } else {
        tickPaint.color = Colors.white.withOpacity(0.08);
      }

      canvas.drawLine(Offset(innerX, innerY), Offset(outerX, outerY), tickPaint);
    }

    final double sweepAngle = (grindSize / 80.0) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 8),
      -math.pi / 2,
      sweepAngle,
      false,
      activePaint,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: '$grindSize',
        style: GoogleFonts.shareTechMono(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: -1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2 - 4),
    );

    final labelPainter = TextPainter(
      text: TextSpan(
        text: 'GRIND CLICK',
        style: GoogleFonts.outfit(
          color: Colors.white30,
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy + 14),
    );
  }

  @override
  bool shouldRepaint(covariant _GrindDialPainter oldDelegate) =>
      oldDelegate.grindSize != grindSize;
}

class _TelemetrySingleCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isInteractive;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _TelemetrySingleCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.isInteractive,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.01),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFDE9E36), size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: Colors.white30,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                value,
                style: GoogleFonts.shareTechMono(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              if (isInteractive)
                Row(
                  children: [
                    GestureDetector(
                      onTap: onDecrement,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.remove, size: 12, color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onIncrement,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, size: 12, color: Colors.white70),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'LOCKED',
                  style: GoogleFonts.outfit(
                    fontSize: 7,
                    color: Colors.white12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TelemetryHudGrid extends StatelessWidget {
  final MachineState state;
  const _TelemetryHudGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MachineCubit>();
    final isInteractive = state.activeMode != 'autopilot';

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 0.9,
      children: [
        _buildHudCard(
          title: 'TEMP',
          value: '${state.waterTemp.toStringAsFixed(1)}°C',
          icon: Icons.thermostat_rounded,
          accentColor: const Color(0xFFDE9E36),
          isInteractive: isInteractive,
          onDecrement: () => cubit.updateWaterTemp(state.waterTemp - 1.0),
          onIncrement: () => cubit.updateWaterTemp(state.waterTemp + 1.0),
        ),
        _buildHudCard(
          title: 'FLOW RATE',
          value: '${state.flowRate.toStringAsFixed(1)} ml/s',
          icon: Icons.water_drop_rounded,
          accentColor: const Color(0xFFDE9E36),
          isInteractive: isInteractive,
          onDecrement: () => cubit.updateFlowRate(state.flowRate - 0.2),
          onIncrement: () => cubit.updateFlowRate(state.flowRate + 0.2),
        ),
        _buildHudCard(
          title: 'SPEED',
          value: '${state.grinderRpm} RPM',
          icon: Icons.rotate_right_rounded,
          accentColor: const Color(0xFFDE9E36),
          isInteractive: isInteractive,
          onDecrement: () => cubit.updateGrinderRpm(state.grinderRpm - 10),
          onIncrement: () => cubit.updateGrinderRpm(state.grinderRpm + 10),
        ),
      ],
    );
  }

  Widget _buildHudCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
    required bool isInteractive,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.01),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accentColor, size: 14),
              const SizedBox(width: 4),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: Colors.white30,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: GoogleFonts.shareTechMono(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isInteractive)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: onDecrement,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.remove, size: 10, color: Colors.white54),
                  ),
                ),
                const SizedBox(width: 14),
                GestureDetector(
                  onTap: onIncrement,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, size: 10, color: Colors.white54),
                  ),
                ),
              ],
            )
          else
            Text(
              'LOCKED',
              style: GoogleFonts.outfit(
                fontSize: 7,
                color: Colors.white12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
        ],
      ),
    );
  }
}

class _LiveTelemetryGraph extends StatefulWidget {
  final bool isBrewing;
  final double currentFlow;
  final double currentWeight;

  const _LiveTelemetryGraph({
    required this.isBrewing,
    required this.currentFlow,
    required this.currentWeight,
  });

  @override
  State<_LiveTelemetryGraph> createState() => _LiveTelemetryGraphState();
}

class _LiveTelemetryGraphState extends State<_LiveTelemetryGraph> {
  Timer? _graphTimer;
  final List<double> _flowPoints = [];
  final List<double> _weightPoints = [];
  final double _maxTimePoints = 40.0;

  @override
  void initState() {
    super.initState();
    _handleTimer();
  }

  @override
  void didUpdateWidget(_LiveTelemetryGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isBrewing != widget.isBrewing) {
      _handleTimer();
    }
  }

  void _handleTimer() {
    if (widget.isBrewing) {
      _graphTimer?.cancel();
      _graphTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
        if (!mounted) return;
        setState(() {
          _flowPoints.add(widget.currentFlow + (math.Random().nextDouble() - 0.5) * 0.1);
          _weightPoints.add(widget.currentWeight);
          
          if (_flowPoints.length > _maxTimePoints) {
            _flowPoints.removeAt(0);
            _weightPoints.removeAt(0);
          }
        });
      });
    } else {
      _graphTimer?.cancel();
      _graphTimer = null;
      if (widget.currentWeight == 0.0) {
        setState(() {
          _flowPoints.clear();
          _weightPoints.clear();
        });
      }
    }
  }

  @override
  void dispose() {
    _graphTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.02)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: _buildTelemetryGrid()),
          Positioned.fill(
            child: _flowPoints.isEmpty
                ? Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.analytics_outlined, color: Colors.white10, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'TELEMETRY STREAM STANDBY',
                          style: GoogleFonts.outfit(
                            color: Colors.white10,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ],
                    ),
                  )
                : CustomPaint(
                    painter: _TelemetryGraphPainter(
                      flowPoints: _flowPoints,
                      weightPoints: _weightPoints,
                      maxPoints: _maxTimePoints,
                    ),
                  ),
          ),
          if (_flowPoints.isNotEmpty)
            Positioned(
              top: 4,
              right: 4,
              child: Row(
                children: [
                  _legendItem('FLOW (ml/s)', const Color(0xFFDE9E36)),
                  const SizedBox(width: 12),
                  _legendItem('WEIGHT (g)', Colors.white30),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _legendItem(String name, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(
          name,
          style: GoogleFonts.outfit(fontSize: 7, fontWeight: FontWeight.bold, color: Colors.white38),
        ),
      ],
    );
  }

  Widget _buildTelemetryGrid() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        4,
        (index) => Container(
          width: double.infinity,
          height: 0.5,
          color: Colors.white.withOpacity(0.02),
        ),
      ),
    );
  }
}

class _TelemetryGraphPainter extends CustomPainter {
  final List<double> flowPoints;
  final List<double> weightPoints;
  final double maxPoints;

  const _TelemetryGraphPainter({
    required this.flowPoints,
    required this.weightPoints,
    required this.maxPoints,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (flowPoints.length < 2) return;

    final widthStep = size.width / (maxPoints - 1);

    final flowPath = Path();
    final double initialX = 0;
    final double initialY = size.height - (flowPoints[0] / 5.0).clamp(0.0, 1.0) * size.height;
    flowPath.moveTo(initialX, initialY);

    for (int i = 1; i < flowPoints.length; i++) {
      final double x = i * widthStep;
      final double y = size.height - (flowPoints[i] / 5.0).clamp(0.0, 1.0) * size.height;
      final double prevX = (i - 1) * widthStep;
      final double prevY = size.height - (flowPoints[i - 1] / 5.0).clamp(0.0, 1.0) * size.height;
      final double controlX = (prevX + x) / 2;
      flowPath.quadraticBezierTo(controlX, prevY, x, y);
    }

    final flowPaint = Paint()
      ..color = const Color(0xFFDE9E36)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final flowFillPath = Path.from(flowPath)
      ..lineTo(flowPoints.length * widthStep, size.height)
      ..lineTo(0, size.height)
      ..close();

    final flowFillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFDE9E36).withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(flowFillPath, flowFillPaint);
    canvas.drawPath(flowPath, flowPaint);

    final weightPath = Path();
    final double initWeightY = size.height - (weightPoints[0] / 250.0).clamp(0.0, 1.0) * size.height;
    weightPath.moveTo(0, initWeightY);

    for (int i = 1; i < weightPoints.length; i++) {
      final double x = i * widthStep;
      final double y = size.height - (weightPoints[i] / 250.0).clamp(0.0, 1.0) * size.height;
      final double prevX = (i - 1) * widthStep;
      final double prevY = size.height - (weightPoints[i - 1] / 250.0).clamp(0.0, 1.0) * size.height;
      final double controlX = (prevX + x) / 2;
      weightPath.quadraticBezierTo(controlX, prevY, x, y);
    }

    final weightPaint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawPath(weightPath, weightPaint);
  }

  @override
  bool shouldRepaint(covariant _TelemetryGraphPainter oldDelegate) => true;
}
