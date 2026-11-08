/// Mesas fictícias por restaurante, com os mesmos identificadores dos
/// dados mock em `contracts/fixtures/restaurants`.
final Map<String, Set<String>> mockTablesByRestaurant = {
  'chill-burger': _numberedTables(20),
  'bar-da-praca': _numberedTables(8),
};

Set<String> _numberedTables(int count) => {
  for (var number = 1; number <= count; number++) '$number',
};
