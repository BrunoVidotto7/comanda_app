/// Fictional tables per restaurant, with the same identifiers as the mock data
/// in `contracts/fixtures/restaurants`.
final Map<String, Set<String>> mockTablesByRestaurant = {
  'chill-burger': _numberedTables(20),
  'bar-da-praca': _numberedTables(8),
};

Set<String> _numberedTables(int count) => {
  for (var number = 1; number <= count; number++) '$number',
};
