import 'package:flutter_test/flutter_test.dart';
import 'package:genui_xbloom/xbloom/x_bloom_cubit.dart';
import 'package:genui_xbloom/xbloom/x_bloom_state.dart';

void main() {
  late XBloomCubit cubit;

  setUp(() {
    cubit = XBloomCubit();
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is correct', () {
    expect(cubit.state.grindSize, 40);
    expect(cubit.state.currentWeight, 0.0);
    expect(cubit.state.isDripperDocked, true);
    expect(cubit.state.ledStatus, 'idle');
  });

  test('updateGrindSize updates state correctly', () {
    cubit.updateGrindSize(60);
    expect(cubit.state.grindSize, 60);
    
    // Test bounds
    cubit.updateGrindSize(81);
    expect(cubit.state.grindSize, 60);
    cubit.updateGrindSize(0);
    expect(cubit.state.grindSize, 60);
  });

  test('setPourPattern updates state correctly', () {
    cubit.setPourPattern('Spiral');
    expect(cubit.state.activePourPattern, 'Spiral');
  });

  test('toggleDripperDocked updates state correctly', () {
    cubit.toggleDripperDocked();
    expect(cubit.state.isDripperDocked, false);
    cubit.toggleDripperDocked();
    expect(cubit.state.isDripperDocked, true);
  });

  test('toggleDripperDocked while brewing pauses and set error', () async {
    cubit.startBrewingSimulated(10.0);
    expect(cubit.state.ledStatus, 'brewing');
    
    cubit.toggleDripperDocked();
    expect(cubit.state.isDripperDocked, false);
    expect(cubit.state.ledStatus, 'error_misaligned');
    
    final weightBefore = cubit.state.currentWeight;
    await Future.delayed(const Duration(milliseconds: 300));
    expect(cubit.state.currentWeight, weightBefore); // Should not increase
  });

  test('startBrewingSimulated increases weight and finishes', () async {
    cubit.startBrewingSimulated(3.0);
    expect(cubit.state.ledStatus, 'brewing');
    expect(cubit.state.targetWeight, 3.0);
    
    // Wait for two ticks (200ms each) -> 1.5 + 1.5 = 3.0
    await Future.delayed(const Duration(milliseconds: 500));
    
    expect(cubit.state.currentWeight, 3.0);
    expect(cubit.state.ledStatus, 'success');
  });

  test('resumeBrewing works only when docked and error_misaligned', () async {
    cubit.startBrewingSimulated(10.0);
    cubit.toggleDripperDocked();
    expect(cubit.state.ledStatus, 'error_misaligned');
    
    // Try to resume while undocked
    cubit.resumeBrewing();
    expect(cubit.state.ledStatus, 'error_misaligned');
    
    // Dock and resume
    cubit.toggleDripperDocked();
    cubit.resumeBrewing();
    expect(cubit.state.ledStatus, 'brewing');
    
    await Future.delayed(const Duration(milliseconds: 250));
    expect(cubit.state.currentWeight, greaterThan(0.0));
  });

  test('reset returns state to initial', () {
    cubit.updateGrindSize(20);
    cubit.startBrewingSimulated(5.0);
    cubit.reset();
    expect(cubit.state, const XBloomState());
  });
}
