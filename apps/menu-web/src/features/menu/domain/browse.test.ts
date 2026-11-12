import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { countProducts, countSectionProducts, parseCategoryId, parseViewMode, selectSections } from "./browse.ts";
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
  test("accepts the three modes", () => {
    assert.equal(parseViewMode("grade"), "grade");
    assert.equal(parseViewMode("feed"), "feed");
    assert.equal(parseViewMode("lista"), "lista");
  });

  test("uses grid for a missing or invalid value", () => {
    assert.equal(parseViewMode(null), "grade");
    assert.equal(parseViewMode("outro"), "grade");
  });
});

describe("parseCategoryId", () => {
  test("keeps an existing category", () => {
    assert.equal(parseCategoryId("b", menu), "b");
  });

  test("discards a nonexistent category", () => {
    assert.equal(parseCategoryId("zzz", menu), null);
    assert.equal(parseCategoryId(null, menu), null);
  });

  test("does not accept a subcategory as a highlight", () => {
    assert.equal(parseCategoryId("a1", menu), null);
  });
});

describe("selectSections", () => {
  test("groups everything by category when none is selected", () => {
    assert.deepEqual(
      selectSections(menu, null).map((s) => [s.id, s.products.map((p) => p.id)]),
      [["a", ["1"]], ["a1", ["2"]], ["b", ["3", "1"]], ["loose", ["9"]]],
    );
  });

  test("shows only the selected category and its subcategories", () => {
    assert.deepEqual(selectSections(menu, "a").map((s) => s.id), ["a", "a1"]);
  });

  test("does not create a section for a category without its own products", () => {
    const withEmptyParent: Menu = {
      categories: [category("p", [], [category("f", ["5"])])],
      looseProducts: [],
    };
    assert.deepEqual(selectSections(withEmptyParent, null).map((s) => s.id), ["f"]);
  });

  test("does not create a loose-products section when there are none", () => {
    const noLoose: Menu = { ...menu, looseProducts: [] };
    assert.ok(selectSections(noLoose, null).every((s) => s.id !== "loose"));
  });
});

describe("countProducts", () => {
  test("counts each product once, even in two categories", () => {
    assert.equal(countProducts(menu), 4);
  });
});

describe("countSectionProducts", () => {
  test("counts each product once across the given sections", () => {
    const shared = product("shared");
    const sections = [
      { id: "a", name: "A", products: [shared, product("a1")] },
      { id: "b", name: "B", products: [shared] },
    ];
    assert.equal(countSectionProducts(sections), 2);
  });
});
