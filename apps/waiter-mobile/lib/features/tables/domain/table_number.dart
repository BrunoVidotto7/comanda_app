const int maxTableDigits = 4;

/// Appends a digit to the number typed on the table keypad.
String appendTableDigit(String current, String digit) {
  if (current.length >= maxTableDigits) return current;
  if (current.isEmpty && digit == '0') return current;
  return current + digit;
}

String removeLastTableDigit(String current) {
  if (current.isEmpty) return current;
  return current.substring(0, current.length - 1);
}
