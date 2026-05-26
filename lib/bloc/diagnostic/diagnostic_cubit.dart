import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../entities/diagnostic_entities.dart';
import 'diagnostic_state.dart';

/// Cubit for handling specialized hardware diagnostic tasks.
class DiagnosticCubit extends Cubit<DiagnosticState> {
  DiagnosticCubit() : super(const DiagnosticState());

  /// Runs a motor test and returns the simulated telemetry result.
  Future<MotorTestResult> testMotor() async {
    emit(state.copyWith(isDiagnosticRunning: true));
    await Future.delayed(const Duration(seconds: 2));
    final result = MotorTestResult(
      status: 'NOMINAL',
      timestamp: DateTime.now(),
      voltage: 12.1,
      current: 1.15,
      rpm: 3200,
    );
    emit(state.copyWith(isDiagnosticRunning: false, lastResult: result));
    return result;
  }

  /// Simulates running the grinder motor in reverse to clear a jam.
  Future<MotorTestResult> runReverseMotor() async {
    emit(state.copyWith(isDiagnosticRunning: true));
    await Future.delayed(const Duration(seconds: 2));
    final result = MotorTestResult(
      status: 'REVERSE SUCCESS',
      timestamp: DateTime.now(),
      voltage: 11.8,
      current: 1.42,
      rpm: 2800,
    );
    emit(state.copyWith(isDiagnosticRunning: false, lastResult: result));
    return result;
  }

  /// Forces the grinder to max coarseness to clear jams.
  Future<GrinderJamResult> setGrinderToMaxCoarser() async {
    emit(state.copyWith(isDiagnosticRunning: true));
    await Future.delayed(const Duration(seconds: 2));
    final result = GrinderJamResult(
      status: 'JAM CLEARED',
      timestamp: DateTime.now(),
      torqueApplied: 4.5,
      limitSwitchReached: true,
    );
    emit(state.copyWith(isDiagnosticRunning: false, lastResult: result));
    return result;
  }

  /// Runs a test of the brewer system (heater and pump).
  Future<BrewerTestResult> testBrewer() async {
    emit(state.copyWith(isDiagnosticRunning: true));
    await Future.delayed(const Duration(seconds: 2));
    final result = BrewerTestResult(
      status: 'OPERATIONAL',
      timestamp: DateTime.now(),
      heaterTemp: 92.5,
      pumpFlowRate: 2.4,
    );
    emit(state.copyWith(isDiagnosticRunning: false, lastResult: result));
    return result;
  }
}
