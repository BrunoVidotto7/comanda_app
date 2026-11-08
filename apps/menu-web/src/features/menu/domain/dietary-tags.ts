const ALLERGEN_LABELS: Record<string, string> = {
  CELERY: "Aipo",
  GLUTEN: "Glúten",
  GRAINS_GLUTEN: "Cereais com glúten",
  CRUSTACEANS: "Crustáceos",
  EGGS: "Ovos",
  FISH: "Peixe",
  LUPIN: "Tremoço",
  MILK: "Leite",
  MOLLUSCS: "Moluscos",
  MUSTARD: "Mostarda",
  NUTS: "Oleaginosas",
  PEANUTS: "Amendoim",
  SHELLFISH: "Frutos do mar",
  SOYA: "Soja",
  SULPHUR: "Enxofre",
  SESAME: "Gergelim",
  SULPHITES: "Sulfitos",
  CEREALS: "Cereais",
  DAIRY: "Laticínios",
  ALMONDS: "Amêndoas",
  BARLEY: "Cevada",
  BRAZIL_NUT: "Castanha-do-pará",
  CASHEW: "Castanha-de-caju",
  HAZELNUTS: "Avelãs",
  KAMUT: "Kamut",
  MACADAMIA: "Macadâmia",
  OATS: "Aveia",
  PECAN: "Noz-pecã",
  PISTACHIOS: "Pistache",
  RYE: "Centeio",
  SPELT: "Espelta",
  WALNUTS: "Nozes",
  WHEAT: "Trigo",
};

const DIETARY_LABELS: Record<string, string> = {
  GLUTEN_FREE: "Sem glúten",
  DAIRY_FREE: "Sem laticínios",
  LACTOSE_FREE: "Sem lactose",
  SUGAR_FREE: "Sem açúcar",
  VEGETARIAN: "Vegetariano",
  VEGAN: "Vegano",
  PLANT_BASED: "À base de plantas",
  HALAL: "Halal",
  KOSHER: "Kosher",
  ORGANIC: "Orgânico",
  NATURAL: "Natural",
  KETO: "Keto",
  PALEO: "Paleo",
  PORK: "Contém porco",
  MILD: "Pouco picante",
  MEDIUM: "Picância média",
  HOT: "Picante",
  VERY_HOT: "Muito picante",
};

function labelsFrom(values: string[], labels: Record<string, string>): string[] {
  return values.flatMap((value) => labels[value.toUpperCase()] ?? []);
}

/**
 * Separa o campo `allergens` (seção 5.11 do MODELS.md), que mistura alergênicos
 * com etiquetas de dieta. Valores desconhecidos são ignorados, como no contrato.
 * O grupo de bebidas (SOFT, SUGARED, NGCI) não é exibido: o contrato não define seu significado.
 */
export function classifyTags(values: readonly string[] | null | undefined) {
  const list = [...(values ?? [])];
  return {
    allergens: labelsFrom(list, ALLERGEN_LABELS),
    dietaryTags: labelsFrom(list, DIETARY_LABELS),
  };
}
