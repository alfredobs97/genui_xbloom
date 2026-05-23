import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'x_bloom_state.dart';

/// Cubit for managing the state of the xBloom Studio coffee machine.
class XBloomCubit extends Cubit<XBloomState> {
  Timer? _brewTimer;
  final _random = Random();

  XBloomCubit() : super(const XBloomState());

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
  /// If becomes false while brewing, pauses the timer and sets status to error.
  void toggleDripperDocked() {
    final newDockedStatus = !state.isDripperDocked;
    
    if (!newDockedStatus && state.ledStatus == 'brewing') {
      _pauseTimer();
      emit(state.copyWith(
        isDripperDocked: newDockedStatus,
        ledStatus: 'error_misaligned',
      ));
    } else {
      emit(state.copyWith(isDripperDocked: newDockedStatus));
    }
  }

  /// Starts the brewing simulation with a target weight.
  /// If randomErrorEnabled is true, has a 50% chance of failing after 1 second.
  void startBrewingSimulated(double target) {
    _stopTimer();
    emit(state.copyWith(
      targetWeight: target,
      currentWeight: 0.0,
      ledStatus: 'brewing',
    ));

    if (state.randomErrorEnabled && _random.nextBool()) {
      // Fail after 1.2 seconds (middle of brewing)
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

  /// Resets the machine to its initial state.
  void reset() {
    _stopTimer();
    emit(const XBloomState());
  }

  /// Manually triggers an error state for demonstration purposes.
  void simulateHardwareError() {
    _stopTimer();
    emit(state.copyWith(
      isDripperDocked: false,
      ledStatus: 'error_misaligned',
    ));
  }

  /// Internal helper to start or resume the periodic timer.
  void _startTimer() {
    _brewTimer?.cancel();
    _brewTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      final newWeight = state.currentWeight + 1.5;
      if (newWeight >= state.targetWeight) {
        _stopTimer();
        emit(state.copyWith(
          currentWeight: state.targetWeight,
          ledStatus: 'success',
        ));
      } else {
        emit(state.copyWith(currentWeight: newWeight));
      }
    });
  }

  /// Internal helper to pause the timer without resetting current progress.
  void _pauseTimer() {
    _brewTimer?.cancel();
    _brewTimer = null;
  }

  /// Internal helper to stop and clear the timer.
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
