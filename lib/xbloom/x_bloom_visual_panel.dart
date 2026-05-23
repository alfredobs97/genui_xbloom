import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'x_bloom_cubit.dart';
import 'x_bloom_state.dart';

/// An ultra-premium, minimalist redesign of the xBloom Studio visual panel.
class XBloomVisualPanel extends StatelessWidget {
  const XBloomVisualPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<XBloomCubit, XBloomState>(
      builder: (context, state) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Status Pill
              _StatusPill(status: state.ledStatus),
              const SizedBox(height: 60),

              // 2. Hero Weight Display
              _HeroScale(
                current: state.currentWeight,
                target: state.targetWeight,
              ),
              const SizedBox(height: 80),

              // 3. Grind Size Control
              _GrindControl(currentSize: state.grindSize),
              const SizedBox(height: 40),

              // 4. Subtle Sensor Control
              _MinimalSensorButton(isDocked: state.isDripperDocked),
            ],
          ),
        );
      },
    );
  }
}

class _StatusPill extends StatefulWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  State<_StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<_StatusPill> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulse = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(_StatusPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) _updateAnimation();
  }

  void _updateAnimation() {
    if (widget.status == 'brewing' || widget.status == 'error_misaligned') {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    switch (widget.status) {
      case 'brewing':
        label = 'BREWING...';
        color = Colors.blueAccent;
        break;
      case 'error_misaligned':
        label = 'CHECK DRIPPER';
        color = Colors.redAccent;
        break;
      case 'success':
        label = 'ENJOY YOUR COFFEE';
        color = Colors.greenAccent;
        break;
      case 'idle':
      default:
        label = 'READY';
        color = Colors.greenAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _pulse,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6, spreadRadius: 1),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroScale extends StatelessWidget {
  final double current;
  final double target;
  const _HeroScale({required this.current, required this.target});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              current.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 84,
                fontWeight: FontWeight.w100, // Ultra-thin
                letterSpacing: -2,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'g',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 24,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Target: ${target.toStringAsFixed(0)}g',
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 14,
            letterSpacing: 1,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _GrindControl extends StatelessWidget {
  final int currentSize;
  const _GrindControl({required this.currentSize});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 20),
          child: Text(
            'GRIND SIZE',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
            thumbColor: Colors.white,
            overlayColor: Colors.white.withValues(alpha: 0.1),
            trackHeight: 1,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            trackShape: const RectangularSliderTrackShape(),
          ),
          child: Slider(
            value: currentSize.toDouble(),
            min: 1,
            max: 80,
            onChanged: (value) {
              context.read<XBloomCubit>().updateGrindSize(value.toInt());
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sizeLabel('1'),
            Text(
              '$currentSize',
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            _sizeLabel('80'),
          ],
        ),
      ],
    );
  }

  Widget _sizeLabel(String text) => Text(
        text,
        style: const TextStyle(color: Colors.white24, fontSize: 12),
      );
}

class _MinimalSensorButton extends StatelessWidget {
  final bool isDocked;
  const _MinimalSensorButton({required this.isDocked});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.4,
      child: TextButton.icon(
        onPressed: () => context.read<XBloomCubit>().toggleDripperDocked(),
        icon: Icon(
          isDocked ? Icons.check_circle_outline : Icons.error_outline,
          size: 14,
          color: Colors.white,
        ),
        label: Text(
          isDocked ? 'SIMULATE SENSOR ERROR' : 'RE-DOCK DRIPPER',
          style: const TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1),
        ),
      ),
    );
  }
}
