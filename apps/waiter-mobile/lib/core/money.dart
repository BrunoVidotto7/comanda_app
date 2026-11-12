/// Converts a contract value, in the currency's main unit, into cents. The
/// app's calculations use integers to avoid accumulating rounding errors.
int toCents(num value) => (value * 100).round();

String formatBrl(int cents) {
  final reais = (cents ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  final centavos = (cents % 100).toString().padLeft(2, '0');
  return 'R\$ $reais,$centavos';
}
