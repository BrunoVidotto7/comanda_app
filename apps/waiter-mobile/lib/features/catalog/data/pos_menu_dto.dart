/// Leitura do cardápio no formato de `IMenuResponse` (MODELS.md, seção 5).
/// Só inclui os campos usados pelo app.
class PosLink {
  const PosLink({required this.id, required this.type});

  factory PosLink.fromJson(Map<String, dynamic> json) =>
      PosLink(id: json['id'] as String, type: json['type'] as String);

  final String id;
  final String type;
}

class PosSectionHours {
  const PosSectionHours({
    required this.dayOfWeek,
    required this.open,
    required this.close,
  });

  factory PosSectionHours.fromJson(Map<String, dynamic> json) =>
      PosSectionHours(
        dayOfWeek: json['dayOfWeek'] as String,
        open: json['open'] as String,
        close: json['close'] as String,
      );

  final String dayOfWeek;
  final String open;
  final String close;
}

class PosEntity {
  PosEntity.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      type = json['type'] as String,
      links = _links(json['links']),
      description = json['description'] as String?,
      available = json['available'] as bool?,
      availableHours = (json['availableHours'] as List<dynamic>? ?? const [])
          .map((h) => PosSectionHours.fromJson(h as Map<String, dynamic>))
          .toList(),
      price = json['price'] as num?,
      dineInPriceOverride = json['dineInPriceOverride'] as num?,
      plu = json['plu'] as String?,
      ageRestriction = json['ageRestriction'] as int?,
      dineinFlag = json['dineinFlag'] as int?,
      defaultQuantity = json['defaultQuantity'] as int?,
      minChoices = json['minChoices'] as int?,
      maxChoices = json['maxChoices'] as int?,
      min = json['min'] as int?,
      max = json['max'] as int?,
      modifierType = json['modifierType'] as String?;

  final String id;
  final String name;
  final String type;
  final List<PosLink> links;
  final String? description;
  final bool? available;
  final List<PosSectionHours> availableHours;
  final num? price;
  final num? dineInPriceOverride;
  final String? plu;
  final int? ageRestriction;
  final int? dineinFlag;
  final int? defaultQuantity;
  final int? minChoices;
  final int? maxChoices;
  final int? min;
  final int? max;
  final String? modifierType;
}

class PosMenuDto {
  const PosMenuDto({required this.root, required this.entities});

  factory PosMenuDto.fromJson(Map<String, dynamic> json) => PosMenuDto(
    root: _links(json['root']),
    entities: (json['entities'] as List<dynamic>)
        .map((e) => PosEntity.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  final List<PosLink> root;
  final List<PosEntity> entities;
}

List<PosLink> _links(Object? json) => (json as List<dynamic>? ?? const [])
    .map((l) => PosLink.fromJson(l as Map<String, dynamic>))
    .toList();
