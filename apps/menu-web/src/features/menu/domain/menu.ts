import type { ModifierType } from "../../../data/contracts.ts";

export interface MenuImage {
  url: string;
  alt: string;
}

export interface MenuOption {
  id: string;
  name: string;
  /** Acréscimo ao escolher a opção. Em grupos de tamanho, é o preço integral. */
  extraPrice: number;
  available: boolean;
  defaultQuantity: number;
  minChoices: number;
  maxChoices: number;
  nestedGroups: MenuOptionGroup[];
}

export interface MenuOptionGroup {
  id: string;
  name: string;
  min: number;
  max: number;
  modifierType: ModifierType;
  /** Verdadeiro nas escolhas de um combo, em que a opção sem acréscimo já está incluída. */
  isComboChoice: boolean;
  options: MenuOption[];
}

export interface MenuProduct {
  id: string;
  type: "ITEM" | "SIZED_ITEM" | "COMBO_MEAL";
  name: string;
  description: string | null;
  /** Preço de consumo no local (DINEIN). */
  price: number;
  /** Verdadeiro quando o preço é o menor entre os tamanhos. */
  priceIsFrom: boolean;
  available: boolean;
  images: MenuImage[];
  plu: string | null;
  calories: string | null;
  alcoholic: boolean;
  ageRestriction: number | null;
  allergens: string[];
  dietaryTags: string[];
  groups: MenuOptionGroup[];
}

export interface MenuCategory {
  id: string;
  name: string;
  description: string | null;
  image: MenuImage | null;
  products: MenuProduct[];
  subcategories: MenuCategory[];
}

export interface Menu {
  categories: MenuCategory[];
  /** Produtos ligados diretamente em `root`, fora de qualquer categoria. */
  looseProducts: MenuProduct[];
}
