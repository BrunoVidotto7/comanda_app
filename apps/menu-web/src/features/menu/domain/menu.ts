import type { ModifierType } from "../../../data/contracts.ts";

export interface MenuImage {
  url: string;
  alt: string;
}

export interface MenuOption {
  id: string;
  name: string;
  /** Surcharge when choosing the option. In size groups, it is the full price. */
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
  /** True for combo choices, where the option without a surcharge is already included. */
  isComboChoice: boolean;
  options: MenuOption[];
}

export interface MenuProduct {
  id: string;
  type: "ITEM" | "SIZED_ITEM" | "COMBO_MEAL";
  name: string;
  description: string | null;
  /** Dine-in price (DINEIN). */
  price: number;
  /** True when the price is the lowest among the sizes. */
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
  /** Products linked directly in `root`, outside any category. */
  looseProducts: MenuProduct[];
}
