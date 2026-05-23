import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'xbloom/x_bloom_cubit.dart';
import 'xbloom/x_bloom_state.dart';
import 'xbloom/x_bloom_visual_panel.dart';
import 'xbloom/x_bloom_assistant_chat.dart';

void main() {
  runApp(const XBloomApp());
}

class XBloomApp extends StatelessWidget {
  const XBloomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'xBloom Studio Controller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050505),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
          surface: const Color(0xFF121212),
        ),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) => XBloomCubit(),
        child: const XBloomDemoScreen(),
      ),
    );
  }
}

class XBloomDemoScreen extends StatelessWidget {
  const XBloomDemoScreen({super.key});

  void _showAssistant(BuildContext context) {
    final cubit = context.read<XBloomCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: cubit,
          child: DraggableScrollableSheet(
            initialChildSize: 0.75,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (_, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Expanded(child: XBloomAssistantChat()),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'STUDIO CONTROLLER',
          style: TextStyle(
            letterSpacing: 3,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: Colors.white70,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white38),
            onPressed: () => context.read<XBloomCubit>().reset(),
            tooltip: 'Reset Machine',
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF1A1A1A), Color(0xFF050505)],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: const XBloomVisualPanel(),
                ),
              ),
            ),
            // Proactive Help Overlay
            Positioned(
              bottom: 20,
              left: 24,
              right: 24,
              child: BlocBuilder<XBloomCubit, XBloomState>(
                buildWhen: (p, c) => p.ledStatus != c.ledStatus,
                builder: (context, state) {
                  if (state.ledStatus != 'error_misaligned') return const SizedBox.shrink();

                  return TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 500),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Opacity(
                          opacity: value.clamp(0.0, 1.0),
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.8), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withValues(alpha: 0.2),
                            blurRadius: 30,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: Colors.blueAccent, size: 28),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Hardware Issue',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                                ),
                                Text(
                                  'AI Assistant is ready to help.',
                                  style: TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _showAssistant(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('GET HELP'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<XBloomCubit, XBloomState>(
        builder: (context, state) {
          final isIdle = state.ledStatus == 'idle' || state.ledStatus == 'success';
          return Container(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            ),
            child: Row(
              children: [
                // Chaos Mode Segment
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: state.randomErrorEnabled 
                        ? Colors.orangeAccent.withValues(alpha: 0.1) 
                        : Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: state.randomErrorEnabled 
                          ? Colors.orangeAccent.withValues(alpha: 0.3) 
                          : Colors.white.withValues(alpha: 0.05)
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.cyclone, 
                          color: state.randomErrorEnabled ? Colors.orangeAccent : Colors.white24, 
                          size: 20
                        ),
                        const SizedBox(width: 12),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CHAOS MODE',
                              style: TextStyle(
                                color: state.randomErrorEnabled ? Colors.orangeAccent : Colors.white38,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              state.randomErrorEnabled ? 'ACTIVE' : 'OFF',
                              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: state.randomErrorEnabled,
                            onChanged: (_) => context.read<XBloomCubit>().toggleRandomError(),
                            activeTrackColor: Colors.orangeAccent.withValues(alpha: 0.5),
                            activeThumbColor: Colors.orangeAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Start Brew Button
                ElevatedButton.icon(
                  onPressed: isIdle 
                    ? () => context.read<XBloomCubit>().startBrewingSimulated(250.0)
                    : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isIdle ? Colors.white : Colors.white10,
                    foregroundColor: isIdle ? Colors.black : Colors.white24,
                    minimumSize: const Size(140, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('START', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
