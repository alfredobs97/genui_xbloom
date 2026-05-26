enum DiagnosticActions {
  motorTest('motor_test'),
  reverseMotor('reverse_motor'),
  brewTest('brew_test'),
  forceCoarse('force_coarse');

  final String name;

  const DiagnosticActions(this.name);

  // from String
  factory DiagnosticActions.fromString(String name) {
    switch (name) {
      case 'motor_test':
        return motorTest;
      case 'reverse_motor':
        return reverseMotor;
      case 'brew_test':
        return brewTest;
      case 'force_coarse':
        return forceCoarse;
      default:
        throw ArgumentError('Unknown diagnostic action: $name');
    }
  }
}
