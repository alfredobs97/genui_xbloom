import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bloc/bloc.dart';
import 'presentation/widgets/widgets.dart';
import 'presentation/screens/screens.dart';
import 'genui/xbloom_genui.dart';

void main() {
  runApp(const XBloomApp());
}

class XBloomApp extends StatefulWidget {
  const XBloomApp({super.key});

  @override
  State<XBloomApp> createState() => _XBloomAppState();
}

class _XBloomAppState extends State<XBloomApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'xBloom Studio Controller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF070708),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDE9E36), // Premium warm amber/bronze
          brightness: Brightness.dark,
          surface: const Color(0xFF111113),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
          bodyMedium: GoogleFonts.outfit(color: Colors.white70, letterSpacing: 0.2),
          bodySmall: GoogleFonts.outfit(color: Colors.white38, fontSize: 11),
          titleMedium: GoogleFonts.lora(color: Colors.white, fontWeight: FontWeight.w500),
          titleLarge: GoogleFonts.lora(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: BlocProvider(create: (context) => MachineCubit(), child: const XBloomDemoScreen()),
    );
  }
}

class XBloomDemoScreen extends StatefulWidget {
  const XBloomDemoScreen({super.key});

  @override
  State<XBloomDemoScreen> createState() => _XBloomDemoScreenState();
}

class _XBloomDemoScreenState extends State<XBloomDemoScreen> {
  late final XBloomDiagnosticOrchestrator _orchestrator;

  @override
  void initState() {
    super.initState();
    _initOrchestrator();
  }

  void _initOrchestrator() {
    const apiKey = String.fromEnvironment('GEMINI_API_KEY');

    if (apiKey.isEmpty) {
      _logApiKeyError();
    }

    _orchestrator = XBloomDiagnosticOrchestrator(
      cubit: context.read<MachineCubit>(),
      apiKey: apiKey,
    );
  }

  void _logApiKeyError() {
    debugPrint('[ERROR] GEMINI_API_KEY is not defined.');
    debugPrint('Please add --dart-define=GEMINI_API_KEY=your_key to your run command');
  }

  @override
  void dispose() {
    _orchestrator.dispose();
    super.dispose();
  }

  void _showAssistant(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => XBloomAssistantScreen(orchestrator: _orchestrator),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'xBLOOM',
              style: GoogleFonts.outfit(
                letterSpacing: 6,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            Text(
              ' STUDIO',
              style: GoogleFonts.lora(
                letterSpacing: 2,
                fontSize: 15,
                fontWeight: FontWeight.w300,
                color: const Color(0xFFDE9E36),
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF070708).withOpacity(0.8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.restart_alt_rounded, color: Colors.white38, size: 20),
            onPressed: () {
              context.read<MachineCubit>().reset();
            },
            tooltip: 'Reset Machine',
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF070708),
        child: Stack(
          children: [
            // Background Subtle Gold Radial Glow
            Positioned(
              top: -150,
              left: -50,
              right: -50,
              child: Container(
                height: 400,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.0,
                    colors: [const Color(0xFFDE9E36).withOpacity(0.04), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Main Content Area
            Positioned.fill(
              child: SafeArea(
                child: Column(
                  children: [
                    // System Connection Status Row
                    const _ConnectionStatusBar(),

                    // Active Workspace Dials & Scale Dashboard
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              XBloomVisualPanel(),
                              SizedBox(height: 40), // Padding to avoid clipping overlay
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<MachineCubit, MachineState>(
        builder: (context, state) {
          final isIdle = state.ledStatus == 'idle' || state.ledStatus == 'success';
          return Container(
            color: const Color(0xFF0A0A0C),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.ledStatus == 'error_misaligned')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131316),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFDE9E36).withOpacity(0.5),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDE9E36).withOpacity(0.08),
                            blurRadius: 24,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDE9E36).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              color: Color(0xFFDE9E36),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Alignment Issue Detected',
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'I can help you troubleshoot and diagnose the error.',
                                  style: GoogleFonts.outfit(color: Colors.white54, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _showAssistant(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDE9E36),
                              foregroundColor: Colors.black,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'DIAGNOSE',
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0C),
                    border: Border(top: BorderSide(color: Colors.white.withOpacity(0.04))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: state.randomErrorEnabled
                                ? const Color(0xFFDE9E36).withOpacity(0.06)
                                : Colors.white.withOpacity(0.02),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: state.randomErrorEnabled
                                  ? const Color(0xFFDE9E36).withOpacity(0.2)
                                  : Colors.white.withOpacity(0.05),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.insights,
                                color: state.randomErrorEnabled
                                    ? const Color(0xFFDE9E36)
                                    : Colors.white24,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CHAOS MODE',
                                    style: GoogleFonts.outfit(
                                      color: state.randomErrorEnabled
                                          ? const Color(0xFFDE9E36)
                                          : Colors.white30,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  Text(
                                    state.randomErrorEnabled ? 'FAILURES ON' : 'SIMULATE NORMAL',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Transform.scale(
                                scale: 0.75,
                                child: Switch(
                                  value: state.randomErrorEnabled,
                                  onChanged: (_) => context.read<MachineCubit>().toggleRandomError(),
                                  activeTrackColor: const Color(0xFFDE9E36).withOpacity(0.4),
                                  activeThumbColor: const Color(0xFFDE9E36),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      ElevatedButton.icon(
                        onPressed: isIdle && state.isDripperDocked
                            ? () => context.read<MachineCubit>().startBrewingSimulated(250.0)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isIdle && state.isDripperDocked
                              ? const Color(0xFFDE9E36)
                              : Colors.white.withOpacity(0.05),
                          foregroundColor: isIdle && state.isDripperDocked
                              ? Colors.black
                              : Colors.white24,
                          minimumSize: const Size(130, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.coffee_maker_rounded, size: 18),
                        label: Text(
                          'BREW',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ConnectionStatusBar extends StatelessWidget {
  const _ConnectionStatusBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.greenAccent),
              ),
              const SizedBox(width: 8),
              Text(
                'CONNECTED (BLE)',
                style: GoogleFonts.outfit(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.greenAccent,
                ),
              ),
            ],
          ),
          BlocBuilder<MachineCubit, MachineState>(
            builder: (context, state) {
              return Row(
                children: [
                  Icon(
                    state.isDripperDocked ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                    size: 12,
                    color: state.isDripperDocked ? Colors.white30 : Colors.redAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    state.isDripperDocked ? 'SENSORS OK' : 'SENSOR ERROR',
                    style: GoogleFonts.outfit(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: state.isDripperDocked ? Colors.white30 : Colors.redAccent,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
