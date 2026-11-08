/// Converte um valor do contrato, na unidade principal da moeda, em centavos.
/// As contas do app usam inteiros para não acumular erro de arredondamento.
int toCents(num value) => (value * 100).round();

String formatBrl(int cents) {
  final reais = (cents ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  final centavos = (cents % 100).toString().padLeft(2, '0');
  return 'R\$ $reais,$centavos';
}
