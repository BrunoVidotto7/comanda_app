/// A count with the noun in the singular or the plural.
String countLabel(int count, String singular, String plural) =>
    count == 1 ? '1 $singular' : '$count $plural';

String itemCountLabel(int count) => countLabel(count, 'item', 'itens');
