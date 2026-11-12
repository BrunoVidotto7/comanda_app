import assert from "node:assert/strict";
import { describe, test } from "node:test";

import type { Menu, MenuCategory, MenuOption, MenuOptionGroup, MenuProduct } from "./menu.ts";
import { findProduct, groupHint, optionPriceLabel, productSlug, productStatusLabel, productTags } from "./product-detail.ts";

const normalized = (value: string) => value.replace(/\s/g, " ");

const product = (id: string, type: MenuProduct["type"] = "ITEM"): MenuProduct => ({
  id,
  type,
  name: id,
  description: null,
  price: 1,
  priceIsFrom: false,
  available: true,
  images: [],
  plu: null,
  calories: null,
  alcoholic: false,
  ageRestriction: null,
  allergens: [],
  dietaryTags: [],
  groups: [],
});

const category = (id: string, products: MenuProduct[], subcategories: MenuCategory[] = []): MenuCategory => ({
  id,
  name: `Categoria ${id}`,
  description: null,
  image: null,
  products,
  subcategories,
});

const group = (extra: Partial<MenuOptionGroup> = {}): MenuOptionGroup => ({
  id: "g",
  name: "Grupo",
  min: 0,
  max: 3,
  modifierType: "MODI",
  isComboChoice: false,
  options: [],
  ...extra,
});

const option = (extra: Partial<MenuOption> = {}): MenuOption => ({
  id: "o",
  name: "Opção",
  extraPrice: 1,
  available: true,
  defaultQuantity: 0,
  minChoices: 0,
  maxChoices: 1,
  nestedGroups: [],
  ...extra,
});

describe("findProduct", () => {
  const menu: Menu = {
    categories: [category("a", [product("1")], [category("s", [product("2")])]), category("b", [product("1", "COMBO_MEAL")])],
    looseProducts: [product("9")],
  };

  test("finds the product and the category name", () => {
    const found = findProduct(menu, productSlug(product("1")));
    assert.equal(found?.product.type, "ITEM");
    assert.equal(found?.categoryName, "Categoria a");
  });

  test("finds a product in a subcategory", () => {
    assert.equal(findProduct(menu, productSlug(product("2")))?.categoryName, "Categoria s");
  });

  test("tells apart products with the same id and different types", () => {
    assert.equal(findProduct(menu, productSlug(product("1", "COMBO_MEAL")))?.categoryName, "Categoria b");
  });

  test("finds a product outside categories", () => {
    const found = findProduct(menu, productSlug(product("9")));
    assert.equal(found?.product.id, "9");
    assert.equal(found?.categoryName, null);
  });

  test("returns null for a nonexistent product", () => {
    assert.equal(findProduct(menu, "item-404"), null);
  });
});

describe("groupHint", () => {
  test("required choice of a fixed quantity", () => {
    assert.equal(groupHint(group({ min: 1, max: 1 })), "escolha 1");
  });

  test("maximum limit in an optional group", () => {
    assert.equal(groupHint(group({ min: 0, max: 3 })), "até 3");
  });

  test("range of choices", () => {
    assert.equal(groupHint(group({ min: 1, max: 3 })), "de 1 a 3");
  });
});

describe("optionPriceLabel", () => {
  test("surcharge on a paid add-on", () => {
    assert.equal(normalized(optionPriceLabel(option({ extraPrice: 1 }), group())), "+ R$ 1,00");
  });

  test("free add-on", () => {
    assert.equal(optionPriceLabel(option({ extraPrice: 0 }), group()), "grátis");
  });

  test("combo option without a surcharge", () => {
    assert.equal(optionPriceLabel(option({ extraPrice: 0 }), group({ isComboChoice: true })), "incluso");
  });

  test("size shows the full price", () => {
    assert.equal(normalized(optionPriceLabel(option({ extraPrice: 2.5 }), group({ modifierType: "SIZE" }))), "R$ 2,50");
  });

  test("unavailable option shows sold out", () => {
    assert.equal(optionPriceLabel(option({ available: false }), group()), "Esgotado");
  });
});

describe("productTags", () => {
  test("has no tags for a plain product", () => {
    assert.deepEqual(productTags(product("p")), []);
  });

  test("lists age restriction, calories, diet tags and allergens in order", () => {
    const tags = productTags({
      ...product("p"),
      ageRestriction: 18,
      calories: "520",
      dietaryTags: ["Vegano"],
      allergens: ["Glúten"],
    });
    assert.deepEqual(tags, [
      { label: "Maiores de 18 anos", warning: true },
      { label: "520 kcal", warning: false },
      { label: "Vegano", warning: false },
      { label: "Contém glúten", warning: true },
    ]);
  });

  test("ignores an age restriction of zero", () => {
    assert.deepEqual(productTags({ ...product("p"), ageRestriction: 0 }), []);
  });
});

describe("productStatusLabel", () => {
  test("shows the price of an available product", () => {
    assert.equal(normalized(productStatusLabel({ ...product("p"), price: 9.5 })), "R$ 9,50");
  });

  test("shows sold out for an unavailable product", () => {
    assert.equal(productStatusLabel({ ...product("p"), available: false }), "Esgotado");
  });
});
