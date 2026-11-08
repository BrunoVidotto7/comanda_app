/**
 * Espelho dos modelos de `contracts/MODELS.md` usados pelo cardápio.
 * Os nomes dos campos seguem o documento exatamente, incluindo `dineinFlag`.
 */

export type PosEntityType =
  | "CATEGORY"
  | "ITEM"
  | "SIZED_ITEM"
  | "MODIFIERS"
  | "COMBO_MEAL"
  | "COMBO_MAIN"
  | "COMBO_SIDE"
  | "IMAGE"
  | "TAX"
  | "SWAP_SELL"
  | "CROSS_SELLS"
  | "INGREDIENTS"
  | "COMBO_ITEM";

export type ModifierType = "MODI" | "SIZE" | "INGR" | "SURC" | "INGM";

export type DayOfWeek =
  | "MONDAY"
  | "TUESDAY"
  | "WEDNESDAY"
  | "THURSDAY"
  | "FRIDAY"
  | "SATURDAY"
  | "SUNDAY";

export interface PosEntityLink {
  id: string;
  type: PosEntityType;
}

export interface IPosEntity {
  id: string;
  name: string;
  type: PosEntityType;
  gfcId?: number | null;
  links: PosEntityLink[];
  posMetadata?: Record<string, string> | null;
}

export interface IPosEntitySectionHours {
  dayOfWeek: DayOfWeek;
  open: string;
  close: string;
}

export interface IPosEntitySection extends IPosEntity {
  description?: string | null;
  available?: boolean | null;
  availableHours?: IPosEntitySectionHours[] | null;
}

export interface IPosEntityItem extends IPosEntity {
  price: number;
  dineInPriceOverride?: number | null;
  takeOutPriceOverride?: number | null;
  deliveryPriceOverride?: number | null;
  description?: string | null;
  available: boolean;
  alcoholic?: boolean | null;
  ageRestriction?: number | null;
  plu?: string | null;
  internalName?: string | null;
  calories?: string | null;
  allergens?: string[] | null;
  barcodes?: string[] | null;
  factor?: number | null;
  deliveryFlag?: number | null;
  pickupFlag?: number | null;
  seatFlag?: number | null;
  dineinFlag?: number | null;
  takeoutFlag?: number | null;
  defaultQuantity?: number | null;
  minChoices?: number | null;
  maxChoices?: number | null;
}

export interface IPosEntityComboMeal extends IPosEntityItem {
  comboMealId: number;
}

export interface IPosEntityModifier extends IPosEntity {
  min: number;
  max: number;
  included?: number | null;
  modifierType?: ModifierType | null;
  internalName?: string | null;
}

export interface IPosEntityImage extends IPosEntity {
  url: string;
  altText?: string | null;
}

export interface IPosEntityTaxRate {
  id: string;
  name: string;
  pickupTax: number;
  deliveryTax: number;
  seatTax: number;
  voucherTax: number;
  bookingTax: number;
}

export interface IPosEntityTaxGroup extends IPosEntity {
  taxRates: IPosEntityTaxRate[];
}

export interface IMenuResponse {
  root: PosEntityLink[];
  entities: IPosEntity[];
}

export interface IHours {
  day: number;
  open: string;
  close: string;
  pickup?: number | null;
  delivery?: number | null;
  seat?: number | null;
  opening?: number | null;
}

export interface IStoreConfigurationResponse {
  locationName?: string | null;
  email?: string | null;
  phone?: string | null;
  liveFlag?: number | null;
  deliveryCharge?: number | null;
  hours?: IHours[] | null;
}
