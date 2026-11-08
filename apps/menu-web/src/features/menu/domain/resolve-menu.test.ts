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

// 2026-11-09 é uma segunda-feira.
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

describe("resolveMenu com o exemplo 5.20 do contrato", () => {
  test("mantém as categorias de root na ordem do contrato", () => {
    assert.deepEqual(contractMenu().categories.map((c) => c.id), ["100", "200", "300"]);
  });

  test("resolve subcategorias e seus produtos", () => {
    const burgers = category(contractMenu().categories, "100");
    assert.deepEqual(burgers.subcategories.map((c) => c.id), ["110"]);
    assert.deepEqual(burgers.subcategories[0].products.map((p) => p.id), ["1002"]);
  });

  test("não lista produto alcançável apenas por swap sell", () => {
    const burgers = category(contractMenu().categories, "100");
    assert.deepEqual(burgers.products.map((p) => p.id), ["1001"]);
  });

  test("resolve a imagem da categoria", () => {
    const burgers = category(contractMenu().categories, "100");
    assert.equal(burgers.image?.url, "https://images.example.com/menu/burgers-section.jpg");
  });

  test("oculta a categoria fora do horário em availableHours", () => {
    const menu = resolveMenu(loadContractExample(), { now: mondayNight });
    assert.deepEqual(menu.categories.map((c) => c.id), ["200", "300"]);
  });

  test("usa alt do contrato e recorre ao nome quando não há altText", () => {
    const drinks = category(contractMenu().categories, "200");
    assert.equal(product(drinks.products, "2001").images[0].alt, "Cola");
  });

  test("preserva dados informativos do produto", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    assert.equal(classic.price, 9.5);
    assert.equal(classic.priceIsFrom, false);
    assert.equal(classic.plu, "1001");
    assert.equal(classic.calories, "650");
  });

  test("separa alergênicos de etiquetas de dieta", () => {
    const veggie = category(contractMenu().categories, "100").subcategories[0].products[0];
    assert.deepEqual(veggie.allergens, ["Glúten", "Soja"]);
    assert.deepEqual(veggie.dietaryTags, ["Vegano"]);
  });

  test("informa restrição de idade e bebida alcoólica", () => {
    const lager = product(category(contractMenu().categories, "200").products, "2010");
    assert.equal(lager.ageRestriction, 18);
    assert.equal(lager.alcoholic, true);
  });

  test("mantém grupos na ordem dos links e ingredientes como INGR", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    assert.deepEqual(classic.groups.map((g) => g.id), ["M-ING-1001", "M-EXTRAS"]);
    assert.equal(classic.groups[0].modifierType, "INGR");
    assert.equal(classic.groups[0].options[0].defaultQuantity, 1);
  });

  test("mantém adicional indisponível visível e com valor", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    const bacon = classic.groups[1].options.find((o) => o.id === "X-BACON");
    assert.equal(bacon?.available, false);
    assert.equal(bacon?.extraPrice, 1.5);
  });

  test("resolve limite por opção e grupo", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    const extras = classic.groups[1];
    assert.equal(extras.max, 3);
    assert.equal(extras.options.find((o) => o.id === "X-CHEESE")?.maxChoices, 2);
  });

  test("resolve grupo aninhado dentro da opção", () => {
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    const sauce = classic.groups[1].options.find((o) => o.id === "X-SAUCE");
    assert.deepEqual(sauce?.nestedGroups.map((g) => g.id), ["M-SAUCE"]);
    assert.deepEqual(sauce?.nestedGroups[0].options.map((o) => o.id), ["S-BBQ", "S-MAYO"]);
  });

  test("transforma tamanhos em grupo SIZE obrigatório com preço a partir de", () => {
    const cola = product(category(contractMenu().categories, "200").products, "2001");
    assert.equal(cola.price, 2.5);
    assert.equal(cola.priceIsFrom, true);
    assert.equal(cola.groups[0].modifierType, "SIZE");
    assert.equal(cola.groups[0].min, 1);
    assert.equal(cola.groups[0].max, 1);
    assert.deepEqual(cola.groups[0].options.map((o) => o.extraPrice), [2.5, 3.2]);
  });

  test("informa o tipo do produto", () => {
    const combo = product(category(contractMenu().categories, "300").products, "3001");
    assert.equal(combo.type, "COMBO_MEAL");
  });

  test("marca as escolhas de combo", () => {
    const combo = product(category(contractMenu().categories, "300").products, "3001");
    assert.ok(combo.groups.every((g) => g.isComboChoice));
    const classic = product(category(contractMenu().categories, "100").products, "1001");
    assert.ok(classic.groups.every((g) => !g.isComboChoice));
  });

  test("resolve combo com escolhas na ordem e acréscimo da opção", () => {
    const combo = product(category(contractMenu().categories, "300").products, "3001");
    assert.deepEqual(combo.groups.map((g) => g.id), ["3001-MAIN", "3001-SIDE-1", "3001-SIDE-2"]);
    assert.equal(combo.groups[1].options.find((o) => o.id === "C-SALAD")?.extraPrice, 0.5);
  });
});

describe("resolveMenu com regras do contrato", () => {
  test("usa o preço de consumo no local quando existe", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "A", type: "ITEM" }], [item("A", { price: 10, dineInPriceOverride: 12 })]),
      { now: mondayNoon },
    );
    assert.equal(menu.categories[0].products[0].price, 12);
  });

  test("exclui produto não oferecido para consumo no local", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "A", type: "ITEM" }, { id: "B", type: "ITEM" }],
        [item("A", { dineinFlag: 0 }), item("B")],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products.map((p) => p.id), ["B"]);
  });

  test("mantém produto indisponível visível", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "A", type: "ITEM" }], [item("A", { available: false })]),
      { now: mondayNoon },
    );
    assert.equal(menu.categories[0].products[0].available, false);
  });

  test("oculta categoria com available false", () => {
    const response: IMenuResponse = {
      root: [{ id: "C", type: "CATEGORY" }],
      entities: [
        { id: "C", name: "C", type: "CATEGORY", available: false, links: [{ id: "A", type: "ITEM" }] } as IPosEntity,
        item("A"),
      ],
    };
    assert.deepEqual(resolveMenu(response, { now: mondayNoon }).categories, []);
  });

  test("oculta categoria sem nenhum produto visível", () => {
    const menu = resolveMenu(singleCategoryMenu([], []), { now: mondayNoon });
    assert.deepEqual(menu.categories, []);
  });

  test("mantém categoria que só tem produtos em subcategoria", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "S", type: "CATEGORY" }],
        [{ id: "S", name: "S", type: "CATEGORY", links: [{ id: "A", type: "ITEM" }] } as IPosEntity, item("A")],
      ),
      { now: mondayNoon },
    );
    assert.equal(menu.categories.length, 1);
  });

  test("ignora link para entidade inexistente", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "X", type: "ITEM" }, { id: "A", type: "ITEM" }], [item("A")]),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products.map((p) => p.id), ["A"]);
  });

  test("diferencia entidades com mesmo id e tipos diferentes", () => {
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

  test("descarta grupo sem opções", () => {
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

  test("interrompe laço entre opção e grupo", () => {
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

  test("coloca grupos de tamanho antes dos demais", () => {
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

  test("descarta produto em tamanhos que não tem tamanho algum", () => {
    const menu = resolveMenu(
      singleCategoryMenu(
        [{ id: "Z", type: "SIZED_ITEM" }, { id: "A", type: "ITEM" }],
        [item("Z", { type: "SIZED_ITEM", price: 0 }), item("A")],
      ),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products.map((p) => p.id), ["A"]);
  });

  test("calcula o preço a partir só com tamanhos disponíveis", () => {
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

  test("retorna em looseProducts o produto direto em root", () => {
    const menu = resolveMenu(
      { root: [{ id: "A", type: "ITEM" }], entities: [item("A")] },
      { now: mondayNoon },
    );
    assert.deepEqual(menu.looseProducts.map((p) => p.id), ["A"]);
  });

  test("respeita janela de horário que atravessa a meia-noite", () => {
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

  test("ignora valor desconhecido em allergens", () => {
    const menu = resolveMenu(
      singleCategoryMenu([{ id: "A", type: "ITEM" }], [item("A", { allergens: ["gluten", "INVENTADO"] })]),
      { now: mondayNoon },
    );
    assert.deepEqual(menu.categories[0].products[0].allergens, ["Glúten"]);
  });
});
