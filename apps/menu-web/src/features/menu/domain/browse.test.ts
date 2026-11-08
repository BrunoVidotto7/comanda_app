import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { countProducts, parseCategoryId, parseViewMode, selectSections } from "./browse.ts";
import type { Menu, MenuCategory, MenuProduct } from "./menu.ts";

const product = (id: string): MenuProduct => ({
  id,
  type: "ITEM",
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

const category = (id: string, products: string[], subcategories: MenuCategory[] = []): MenuCategory => ({
  id,
  name: `Categoria ${id}`,
  description: null,
  image: null,
  products: products.map(product),
  subcategories,
});

const menu: Menu = {
  categories: [category("a", ["1"], [category("a1", ["2"])]), category("b", ["3", "1"])],
  looseProducts: [product("9")],
};

describe("parseViewMode", () => {
  test("aceita os três modos", () => {
    assert.equal(parseViewMode("grade"), "grade");
    assert.equal(parseViewMode("feed"), "feed");
    assert.equal(parseViewMode("lista"), "lista");
  });

  test("usa grade para valor ausente ou inválido", () => {
    assert.equal(parseViewMode(null), "grade");
    assert.equal(parseViewMode("outro"), "grade");
  });
});

describe("parseCategoryId", () => {
  test("mantém categoria existente", () => {
    assert.equal(parseCategoryId("b", menu), "b");
  });

  test("descarta categoria inexistente", () => {
    assert.equal(parseCategoryId("zzz", menu), null);
    assert.equal(parseCategoryId(null, menu), null);
  });

  test("não aceita subcategoria como destaque", () => {
    assert.equal(parseCategoryId("a1", menu), null);
  });
});

describe("selectSections", () => {
  test("agrupa tudo por categoria quando nenhuma está selecionada", () => {
    assert.deepEqual(
      selectSections(menu, null).map((s) => [s.id, s.products.map((p) => p.id)]),
      [["a", ["1"]], ["a1", ["2"]], ["b", ["3", "1"]], ["loose", ["9"]]],
    );
  });

  test("mostra só a categoria selecionada e suas subcategorias", () => {
    assert.deepEqual(selectSections(menu, "a").map((s) => s.id), ["a", "a1"]);
  });

  test("não cria seção para categoria sem produto próprio", () => {
    const withEmptyParent: Menu = {
      categories: [category("p", [], [category("f", ["5"])])],
      looseProducts: [],
    };
    assert.deepEqual(selectSections(withEmptyParent, null).map((s) => s.id), ["f"]);
  });

  test("não cria seção de avulsos quando não há", () => {
    const noLoose: Menu = { ...menu, looseProducts: [] };
    assert.ok(selectSections(noLoose, null).every((s) => s.id !== "loose"));
  });
});

describe("countProducts", () => {
  test("conta cada produto uma vez, mesmo em duas categorias", () => {
    assert.equal(countProducts(menu), 4);
  });
});
