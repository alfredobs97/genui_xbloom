import 'package:meta/meta.dart';

/// Base class for all diagnostic test results.
@immutable
abstract class DiagnosticResult {
  final String status;
  final DateTime timestamp;

  const DiagnosticResult({required this.status, required this.timestamp});
}

/// Result of a motor test.
class MotorTestResult extends DiagnosticResult {
  final double voltage;
  final double current;
  final int rpm;

  const MotorTestResult({
    required super.status,
    required super.timestamp,
    required this.voltage,
    required this.current,
    required this.rpm,
  });

  @override
  String toString() => 'Motor Test: $status | $voltage V | $current A | $rpm RPM';
}

/// Result of a grinder jam clearing operation.
class GrinderJamResult extends DiagnosticResult {
  final double torqueApplied;
  final bool limitSwitchReached;

  const GrinderJamResult({
    required super.status,
    required super.timestamp,
    required this.torqueApplied,
    required this.limitSwitchReached,
  });

  @override
  String toString() =>
      'Grinder Jam: $status | Torque: ${torqueApplied}Nm | Limit: $limitSwitchReached';
}

/// Result of a brewer system test.
class BrewerTestResult extends DiagnosticResult {
  final double heaterTemp;
  final double pumpFlowRate;

  const BrewerTestResult({
    required super.status,
    required super.timestamp,
    required this.heaterTemp,
    required this.pumpFlowRate,
  });

  @override
  String toString() => 'Brewer Test: $status | Temp: $heaterTemp°C | Flow: ${pumpFlowRate}ml/s';
}
