import assert from "node:assert/strict";
import { describe, test } from "node:test";

import type { Menu, MenuCategory, MenuOption, MenuOptionGroup, MenuProduct } from "./menu.ts";
import { findProduct, groupHint, optionPriceLabel, productSlug } from "./product-detail.ts";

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

  test("encontra produto e o nome da categoria", () => {
    const found = findProduct(menu, productSlug(product("1")));
    assert.equal(found?.product.type, "ITEM");
    assert.equal(found?.categoryName, "Categoria a");
  });

  test("encontra produto em subcategoria", () => {
    assert.equal(findProduct(menu, productSlug(product("2")))?.categoryName, "Categoria s");
  });

  test("diferencia produtos de mesmo id e tipos diferentes", () => {
    assert.equal(findProduct(menu, productSlug(product("1", "COMBO_MEAL")))?.categoryName, "Categoria b");
  });

  test("encontra produto fora de categorias", () => {
    const found = findProduct(menu, productSlug(product("9")));
    assert.equal(found?.product.id, "9");
    assert.equal(found?.categoryName, null);
  });

  test("retorna null para produto inexistente", () => {
    assert.equal(findProduct(menu, "item-404"), null);
  });
});

describe("groupHint", () => {
  test("escolha obrigatória de quantidade fixa", () => {
    assert.equal(groupHint(group({ min: 1, max: 1 })), "escolha 1");
  });

  test("limite máximo em grupo opcional", () => {
    assert.equal(groupHint(group({ min: 0, max: 3 })), "até 3");
  });

  test("intervalo de escolhas", () => {
    assert.equal(groupHint(group({ min: 1, max: 3 })), "de 1 a 3");
  });
});

describe("optionPriceLabel", () => {
  test("acréscimo em adicional pago", () => {
    assert.equal(normalized(optionPriceLabel(option({ extraPrice: 1 }), group())), "+ R$ 1,00");
  });

  test("adicional sem custo", () => {
    assert.equal(optionPriceLabel(option({ extraPrice: 0 }), group()), "grátis");
  });

  test("opção de combo sem acréscimo", () => {
    assert.equal(optionPriceLabel(option({ extraPrice: 0 }), group({ isComboChoice: true })), "incluso");
  });

  test("tamanho mostra o preço integral", () => {
    assert.equal(normalized(optionPriceLabel(option({ extraPrice: 2.5 }), group({ modifierType: "SIZE" }))), "R$ 2,50");
  });

  test("opção indisponível informa esgotado", () => {
    assert.equal(optionPriceLabel(option({ available: false }), group()), "Esgotado");
  });
});
