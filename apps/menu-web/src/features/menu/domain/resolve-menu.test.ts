import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { describe, test } from "node:test";

import type { IMenuResponse, IPosEntity } from "../../../data/contracts.ts";
import type { MenuCategory, MenuProduct } from "./menu.ts";
import { resolveMenu } from "./resolve-menu.ts";

function loadContractExample(): IMenuResponse {
  const models = readFileSync("../../contracts/MODELS.md", "utf8");
  const match = models.match(/### 5\.20[\s\S]*?```json\r?\n([\s\S]*?)```/);
  assert.ok(match, "exemplo 5.20 não encontrado no MODELS.md");
  return JSON.parse(match[1]) as IMenuResponse;
}

// 2026-11-09 is a Monday.
const mondayNoon = new Date(2026, 10, 9, 12, 0);
const mondayNight = new Date(2026, 10, 9, 23, 0);

const contractMenu = () => resolveMenu(loadContractExample(), { now: mondayNoon });

function category(categories: MenuCategory[], id: string): MenuCategory {
  const found = categories.find((c) => c.id === id);
  assert.ok(found, `categoria ${id} não encontrada`);
  return found;
}

function product(products: MenuProduct[], id: string): MenuProduct {
  const found = products.find((p) => p.id === id);
  assert.ok(found, `produto ${id} não encontrado`);
  return found;
}

const item = (id: string, extra: object = {}): IPosEntity =>
  ({ id, name: id, type: "ITEM", price: 1, available: true, links: [], ...extra }) as IPosEntity;

function singleCategoryMenu(links: IPosEntity["links"], entities: IPosEntity[]): IMenuResponse {
  return {
    root: [{ id: "C", type: "CATEGORY" }],
    entities: [{ id: "C", name: "C", type: "CATEGORY", links } as IPosEntity, ...entities],
  };
}

describe("resolveMenu with the contract's example 5.20", () => {
  test("keeps the root categories in the contract order", () => {
    assert.deepEqual(contractMenu().categories.map((c) => c.id), ["100", "200", "300"]);
  });

  test("resolves subcategories and their products", () => {
    const burgers = category(contractMenu().categories, "100");
    assert.deepEqual(burgers.subcategories.map((c) => c.id), ["110"]);
    assert.deepEqual(burgers.subcategories[0].products.map((p) => p.id), ["1002"]);
  });

  test("does not list a product reachable only through swap sell", () => {
    const burgers = category(contractMenu().categories, "100");
    assert.deepEqual(burgers.products.map((p) => p.id), ["1001"]);
  });

  test("resolves the category image", () => {
    const burgers = category(contractMenu().categories, "100");
    assert.equal(burgers.image?.url, "https://images.example.com/menu/burgers-section.jpg");
  });

  test("hides the category outside its availableHours", () => {
    const menu = resolveMenu(loadContractExample(), { now: mondayNight });
    assert.deepEqual(menu.categories.map((c) => c.id), ["200", "300"]);
  });

  test("uses the contract alt text and falls back to the name when there is no altText", () => {
    const drinks = category(contractMenu().categories, "200");
    assert.equal(product(drinks.products, "2001").images[0].alt, "Cola");
  });

  test("keeps the product's informational data", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    assert.equal(classic.price, 9.5);
    assert.equal(classic.priceIsFrom, false);
    assert.equal(classic.plu, "1001");
    assert.equal(classic.calories, "650");
  });

  test("separates allergens from diet tags", () => {
    const veggie = category(contractMenu().categories, "100").subcategories[0].products[0];
    assert.deepEqual(veggie.allergens, ["Glúten", "Soja"]);
    assert.deepEqual(veggie.dietaryTags, ["Vegano"]);
  });

  test("reports age restriction and alcoholic beverage", () => {
    const lager = product(category(contractMenu().categories, "200").products, "2010");
    assert.equal(lager.ageRestriction, 18);
    assert.equal(lager.alcoholic, true);
  });

  test("keeps groups in link order and ingredients as INGR", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    assert.deepEqual(classic.groups.map((g) => g.id), ["M-ING-1001", "M-EXTRAS"]);
    assert.equal(classic.groups[0].modifierType, "INGR");
    assert.equal(classic.groups[0].options[0].defaultQuantity, 1);
  });

  test("keeps an unavailable add-on visible and with its price", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    const bacon = classic.groups[1].options.find((o) => o.id === "X-BACON");
    assert.equal(bacon?.available, false);
    assert.equal(bacon?.extraPrice, 1.5);
  });

  test("resolves per-option and per-group limits", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    const extras = classic.groups[1];
    assert.equal(extras.max, 3);
    assert.equal(extras.options.find((o) => o.id === "X-CHEESE")?.maxChoices, 2);
  });

  test("resolves a group nested inside the option", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    const sauce = classic.groups[1].options.find((o) => o.id === "X-SAUCE");
    assert.deepEqual(sauce?.nestedGroups.map((g) => g.id), ["M-SAUCE"]);
    assert.deepEqual(sauce?.nestedGroups[0].options.map((o) => o.id), ["S-BBQ", "S-MAYO"]);
  });

  test("turns sizes into a required SIZE group with a starting-at price", () => {
    const cola = product(category(contractMenu().categories, "200").products, "2001");
    assert.equal(cola.price, 2.5);
    assert.equal(cola.priceIsFrom, true);
    assert.equal(cola.groups[0].modifierType, "SIZE");
    assert.equal(cola.groups[0].min, 1);
    assert.equal(cola.groups[0].max, 1);
    assert.deepEqual(cola.groups[0].options.map((o) => o.extraPrice), [2.5, 3.2]);
  });

  test("reports the product type", () => {
    const combo = product(category(contractMenu().categories, "300").products, "3001");
    assert.equal(combo.type, "COMBO_MEAL");
  });

  test("marks the combo choices", () => {
    const combo = product(category(contractMenu().categories, "300").products, "3001");
    assert.ok(combo.groups.every((g) => g.isComboChoice));
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    assert.ok(classic.groups.every((g) => !g.isComboChoice));
  });

  test("resolves a combo with choices in order and the option surcharge", () => {
    const combo = product(category(contractMenu().categories, "300").products, "3001");
    assert.deepEqual(combo.groups.map((g) => g.id), ["3001-MAIN", "3001-SIDE-1", "3001-SIDE-2"]);
    assert.equal(combo.groups[1].options.find((o) => o.id === "C-SALAD")?.extraPrice, 0.5);
  });
});

describe("resolveMenu with the contract rules", () => {
  test("uses the dine-in price when there is one", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "A", type: "ITEM" }], [item("A", { price: 10, dineInPriceOverride: 12 })]),
      { now: mondayNoon },
    );
    assert.equal(menu.categories[0].products[0].price, 12);
  });

  test("excludes a product not offered for dine-in", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "A", type: "ITEM" }, { id: "B", type: "ITEM" }],
        [item("A", { dineinFlag: 0 }), item("B")],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products.map((p) => p.id), ["B"]);
  });

  test("keeps an unavailable product visible", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "A", type: "ITEM" }], [item("A", { available: false })]),
      { now: mondayNoon },
    );
    assert.equal(menu.categories[0].products[0].available, false);
  });

  test("hides a category with available false", () => {
    const response: IMenuResponse = {
      root: [{ id: "C", type: "CATEGORY" }],
      entities: [
        { id: "C", name: "C", type: "CATEGORY", available: false, links: [{ id: "A", type: "ITEM" }] } as IPosEntity,
        item("A"),
      ],
    };
    assert.deepEqual(resolveMenu(response, { now: mondayNoon }).categories, []);
  });

  test("hides a category without any visible product", () => {
    const menu = resolveMenu(singleCategoryMenu([], []), { now: mondayNoon });
    assert.deepEqual(menu.categories, []);
  });

  test("keeps a category that only has products in subcategories", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "S", type: "CATEGORY" }],
        [{ id: "S", name: "S", type: "CATEGORY", links: [{ id: "A", type: "ITEM" }] } as IPosEntity, item("A")],
      ),
      { now: mondayNoon },
    );
    assert.equal(menu.categories.length, 1);
  });

  test("ignores a link to a nonexistent entity", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "X", type: "ITEM" }, { id: "A", type: "ITEM" }], [item("A")]),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products.map((p) => p.id), ["A"]);
  });

  test("tells apart entities with the same id and different types", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "A", type: "ITEM" }],
        [
          item("A", { links: [{ id: "A", type: "IMAGE" }] }),
          { id: "A", name: "foto", type: "IMAGE", url: "/a.jpg", links: [] } as IPosEntity,
        ],
      ),
      { now: mondayNoon },
    );
    assert.equal(menu.categories[0].products[0].images[0].url, "/a.jpg");
  });

  test("discards a group without options", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "A", type: "ITEM" }],
        [
          item("A", { links: [{ id: "G", type: "MODIFIERS" }] }),
          { id: "G", name: "G", type: "MODIFIERS", min: 0, max: 1, links: [] } as IPosEntity,
        ],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products[0].groups, []);
  });

  test("breaks a loop between option and group", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "A", type: "ITEM" }],
        [
          item("A", { links: [{ id: "G", type: "MODIFIERS" }] }),
          { id: "G", name: "G", type: "MODIFIERS", min: 0, max: 1, links: [{ id: "O", type: "ITEM" }] } as IPosEntity,
          item("O", { links: [{ id: "G", type: "MODIFIERS" }] }),
        ],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products[0].groups[0].options[0].nestedGroups, []);
  });

  test("puts size groups before the others", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "A", type: "ITEM" }],
        [
          item("A", { links: [{ id: "G1", type: "MODIFIERS" }, { id: "G2", type: "MODIFIERS" }] }),
          { id: "G1", name: "G1", type: "MODIFIERS", min: 0, max: 1, links: [{ id: "O", type: "ITEM" }] } as IPosEntity,
          { id: "G2", name: "G2", type: "MODIFIERS", min: 1, max: 1, modifierType: "SIZE", links: [{ id: "O", type: "ITEM" }] } as IPosEntity,
          item("O"),
        ],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products[0].groups.map((g) => g.id), ["G2", "G1"]);
  });

  test("discards a sized product that has no size at all", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "Z", type: "SIZED_ITEM" }, { id: "A", type: "ITEM" }],
        [item("Z", { type: "SIZED_ITEM", price: 0 }), item("A")],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products.map((p) => p.id), ["A"]);
  });

  test("computes the starting-at price only from available sizes", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "Z", type: "SIZED_ITEM" }],
        [
          item("Z", { type: "SIZED_ITEM", price: 0, links: [{ id: "S", type: "ITEM" }, { id: "L", type: "ITEM" }] }),
          item("S", { price: 2, available: false }),
          item("L", { price: 3 }),
        ],
      ),
      { now: mondayNoon },
    );
    assert.equal(menu.categories[0].products[0].price, 3);
  });

  test("returns the product directly in root in looseProducts", () => {
    const menu = resolveMenu(
      { root: [{ id: "A", type: "ITEM" }], entities: [item("A")] },
      { now: mondayNoon },
    );
    assert.deepEqual(menu.looseProducts.map((p) => p.id), ["A"]);
  });

  test("respects a time window that crosses midnight", () => {
    const response = (): IMenuResponse => ({
      root: [{ id: "C", type: "CATEGORY" }],
      entities: [
        {
          id: "C", name: "C", type: "CATEGORY",
          availableHours: [{ dayOfWeek: "MONDAY", open: "22:00:00", close: "02:00:00" }],
          links: [{ id: "A", type: "ITEM" }],
        } as IPosEntity,
        item("A"),
      ],
    });
    assert.equal(resolveMenu(response(), { now: mondayNight }).categories.length, 1);
    const tuesdayEarly = new Date(2026, 10, 10, 1, 0);
    assert.equal(resolveMenu(response(), { now: tuesdayEarly }).categories.length, 1);
    assert.equal(resolveMenu(response(), { now: mondayNoon }).categories.length, 0);
  });

  test("ignores an unknown value in allergens", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "A", type: "ITEM" }], [item("A", { allergens: ["gluten", "INVENTADO"] })]),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products[0].allergens, ["Glúten"]);
  });
});
