const int maxTableDigits = 4;

/// Acrescenta um dígito ao número digitado no teclado da mesa.
String appendTableDigit(String current, String digit) {
  if (current.length >= maxTableDigits) return current;
  if (current.isEmpty && digit == '0') return current;
  return current + digit;
}

String removeLastTableDigit(String current) {
  if (current.isEmpty) return current;
  return current.substring(0, current.length - 1);
}
