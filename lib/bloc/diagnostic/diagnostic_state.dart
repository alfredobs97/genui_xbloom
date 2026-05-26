import 'package:genui_xbloom/entities/entities.dart';
import 'package:meta/meta.dart';

@immutable
class DiagnosticState {
  final bool isDiagnosticRunning;
  final bool isDripperDocked;
  final DiagnosticResult? lastResult;

  const DiagnosticState({
    this.isDiagnosticRunning = false,
    this.isDripperDocked = false,
    this.lastResult,
  });

  DiagnosticState copyWith({
    bool? isDiagnosticRunning,
    bool? isDripperDocked,
    DiagnosticResult? lastResult,
  }) {
    return DiagnosticState(
      isDiagnosticRunning: isDiagnosticRunning ?? this.isDiagnosticRunning,
      isDripperDocked: isDripperDocked ?? this.isDripperDocked,
      lastResult: lastResult ?? this.lastResult,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiagnosticState &&
          runtimeType == other.runtimeType &&
          isDiagnosticRunning == other.isDiagnosticRunning &&
          isDripperDocked == other.isDripperDocked &&
          lastResult == other.lastResult;

  @override
  int get hashCode => isDiagnosticRunning.hashCode ^ isDripperDocked.hashCode ^ lastResult.hashCode;
}
