import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'machine_state.dart';

/// Cubit for managing the state of the xBloom Studio coffee machine.
class MachineCubit extends Cubit<MachineState> {
  Timer? _brewTimer;
  final _random = Random();

  MachineCubit() : super(const MachineState());

  /// Updates the grind size (1 to 80).
  /// If randomErrorEnabled is true, has a chance to trigger a hardware error.
  void updateGrindSize(int size) {
    if (size < 1 || size > 80) return;

    emit(state.copyWith(grindSize: size));

    if (state.randomErrorEnabled && _random.nextDouble() < 0.3) {
      // 30% chance to fail on adjustment
      simulateHardwareError();
    }
  }

  /// Sets the active pour pattern.
  void setPourPattern(String pattern) {
    emit(state.copyWith(activePourPattern: pattern));
  }

  /// Toggles the random error simulation flag.
  void toggleRandomError() {
    emit(state.copyWith(randomErrorEnabled: !state.randomErrorEnabled));
  }

  /// Toggles the dripper docked status.
  void toggleDripperDocked() {
    final newDockedStatus = !state.isDripperDocked;

    if (!newDockedStatus && state.ledStatus == 'brewing') {
      _pauseTimer();
      emit(state.copyWith(isDripperDocked: newDockedStatus, ledStatus: 'error_misaligned'));
    } else {
      emit(state.copyWith(isDripperDocked: newDockedStatus));
    }
  }

  /// Updates the water temperature.
  void updateWaterTemp(double temp) {
    if (temp < 40.0 || temp > 98.0) return;
    emit(state.copyWith(waterTemp: temp));
  }

  /// Updates the water flow rate.
  void updateFlowRate(double rate) {
    if (rate < 1.0 || rate > 4.0) return;
    emit(state.copyWith(flowRate: rate));
  }

  /// Updates the grinder rotation speed (RPM).
  void updateGrinderRpm(int rpm) {
    if (rpm < 60 || rpm > 120) return;
    emit(state.copyWith(grinderRpm: rpm));
  }

  /// Changes the active operating mode.
  void changeMode(String mode) {
    emit(state.copyWith(activeMode: mode));
  }

  /// Starts the brewing simulation with a target weight.
  void startBrewingSimulated(double target) {
    _stopTimer();
    emit(state.copyWith(targetWeight: target, currentWeight: 0.0, ledStatus: 'brewing'));

    if (state.randomErrorEnabled && _random.nextBool()) {
      // Fail after 1.2 seconds
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (state.ledStatus == 'brewing') {
          simulateHardwareError();
        }
      });
    }

    _startTimer();
  }

  /// Resumes brewing if the dripper is docked and status was error_misaligned.
  void resumeBrewing() {
    if (state.isDripperDocked && state.ledStatus == 'error_misaligned') {
      emit(state.copyWith(ledStatus: 'brewing'));
      _startTimer();
    }
  }

  /// Tares/zeros the current weight of the scale.
  void tareScale() {
    emit(state.copyWith(currentWeight: 0.0));
  }

  /// Resets the machine to its initial state.
  void reset() {
    _stopTimer();
    emit(const MachineState());
  }

  /// Manually triggers an error state for demonstration purposes.
  void simulateHardwareError() {
    _stopTimer();
    emit(state.copyWith(isDripperDocked: false, ledStatus: 'error_misaligned'));
  }

  void _startTimer() {
    _brewTimer?.cancel();
    _brewTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      // 5 ticks per second, weight increment matches state.flowRate * 0.2 with subtle noise
      final double flowNoise = (_random.nextDouble() - 0.5) * 0.15;
      final double activeFlow = (state.flowRate + flowNoise).clamp(1.0, 4.0);
      final double weightAdded = activeFlow * 0.2;
      
      final newWeight = state.currentWeight + weightAdded;
      if (newWeight >= state.targetWeight) {
        _stopTimer();
        emit(state.copyWith(currentWeight: state.targetWeight, ledStatus: 'success'));
      } else {
        emit(state.copyWith(currentWeight: newWeight));
      }
    });
  }

  void _pauseTimer() {
    _brewTimer?.cancel();
    _brewTimer = null;
  }

  void _stopTimer() {
    _brewTimer?.cancel();
    _brewTimer = null;
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
