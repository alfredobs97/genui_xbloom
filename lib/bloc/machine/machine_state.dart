import 'package:meta/meta.dart';

/// Represents the state of the xBloom Studio coffee machine.
@immutable
class MachineState {
  final int grindSize;
  final double currentWeight;
  final double targetWeight;
  final bool isDripperDocked;
  final String ledStatus;
  final String activePourPattern;
  final bool randomErrorEnabled;
  final double waterTemp;
  final double flowRate;
  final int grinderRpm;
  final String activeMode;

  const MachineState({
    this.grindSize = 40,
    this.currentWeight = 0.0,
    this.targetWeight = 0.0,
    this.isDripperDocked = true,
    this.ledStatus = 'idle',
    this.activePourPattern = 'None',
    this.randomErrorEnabled = false,
    this.waterTemp = 93.0,
    this.flowRate = 3.2,
    this.grinderRpm = 80,
    this.activeMode = 'freesolo',
  });

  /// Creates a copy of this state with the given fields replaced by the new values.
  MachineState copyWith({
    int? grindSize,
    double? currentWeight,
    double? targetWeight,
    bool? isDripperDocked,
    String? ledStatus,
    String? activePourPattern,
    bool? randomErrorEnabled,
    double? waterTemp,
    double? flowRate,
    int? grinderRpm,
    String? activeMode,
  }) {
    return MachineState(
      grindSize: grindSize ?? this.grindSize,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      isDripperDocked: isDripperDocked ?? this.isDripperDocked,
      ledStatus: ledStatus ?? this.ledStatus,
      activePourPattern: activePourPattern ?? this.activePourPattern,
      randomErrorEnabled: randomErrorEnabled ?? this.randomErrorEnabled,
      waterTemp: waterTemp ?? this.waterTemp,
      flowRate: flowRate ?? this.flowRate,
      grinderRpm: grinderRpm ?? this.grinderRpm,
      activeMode: activeMode ?? this.activeMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MachineState &&
          runtimeType == other.runtimeType &&
          grindSize == other.grindSize &&
          currentWeight == other.currentWeight &&
          targetWeight == other.targetWeight &&
          isDripperDocked == other.isDripperDocked &&
          ledStatus == other.ledStatus &&
          activePourPattern == other.activePourPattern &&
          randomErrorEnabled == other.randomErrorEnabled &&
          waterTemp == other.waterTemp &&
          flowRate == other.flowRate &&
          grinderRpm == other.grinderRpm &&
          activeMode == other.activeMode;

  @override
  int get hashCode =>
      grindSize.hashCode ^
      currentWeight.hashCode ^
      targetWeight.hashCode ^
      isDripperDocked.hashCode ^
      ledStatus.hashCode ^
      activePourPattern.hashCode ^
      randomErrorEnabled.hashCode ^
      waterTemp.hashCode ^
      flowRate.hashCode ^
      grinderRpm.hashCode ^
      activeMode.hashCode;

  @override
  String toString() {
    return 'XBloomState(grindSize: $grindSize, currentWeight: $currentWeight, targetWeight: $targetWeight, isDripperDocked: $isDripperDocked, ledStatus: $ledStatus, activePourPattern: $activePourPattern, randomErrorEnabled: $randomErrorEnabled, waterTemp: $waterTemp, flowRate: $flowRate, grinderRpm: $grinderRpm, activeMode: $activeMode)';
  }
}
