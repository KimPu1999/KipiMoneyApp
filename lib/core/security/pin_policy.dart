class PinPolicy {
  static const length = 6;
  static String? validate(String pin) {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) return 'PIN must contain 6 digits';
    if (RegExp(r'^(\d)\1{5}$').hasMatch(pin)) return 'Choose a less predictable PIN';
    if ('01234567890123456789'.contains(pin) || '98765432109876543210'.contains(pin)) return 'Choose a less predictable PIN';
    return null;
  }
}
