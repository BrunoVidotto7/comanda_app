import assert from "node:assert/strict";
import { describe, test } from "node:test";

import type { Menu, MenuCategory, MenuProduct } from "./menu.ts";
import { filterMenu } from "./search.ts";

const product = (id: string, name: string): MenuProduct => ({
  id,
  type: "ITEM",
  name,
  description: "Descrição com pão",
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

const category = (id: string, name: string, products: MenuProduct[], subcategories: MenuCategory[] = []): MenuCategory => ({
  id,
  name,
  description: null,
  image: null,
  products,
  subcategories,
});

const menu: Menu = {
  categories: [
    category(
      "h",
      "Hambúrgueres",
      [product("1", "Clássico"), product("2", "Duplo")],
      [category("v", "Vegetarianos", [product("3", "Grão de bico")])],
    ),
    category("b", "Bebidas", [product("4", "Limonada"), product("5", "Refrigerante")]),
  ],
  looseProducts: [product("9", "Brinde Limão")],
};

const ids = (result: Menu) =>
  result.categories.flatMap(function collect(c): string[] {
    return [...c.products.map((p) => p.id), ...c.subcategories.flatMap(collect)];
  });

describe("filterMenu", () => {
  test("devolve o cardápio inteiro quando a busca está vazia", () => {
    assert.equal(filterMenu(menu, "   "), menu);
  });

  test("encontra pelo nome do prato", () => {
    assert.deepEqual(ids(filterMenu(menu, "limonada")), ["4"]);
  });

  test("ignora acentos e maiúsculas", () => {
    assert.deepEqual(ids(filterMenu(menu, "CLASSICO")), ["1"]);
    assert.deepEqual(ids(filterMenu(menu, "grão")), ["3"]);
  });

  test("não busca na descrição", () => {
    assert.deepEqual(ids(filterMenu(menu, "pão")), []);
  });

  test("nome da categoria traz todos os seus produtos", () => {
    assert.deepEqual(ids(filterMenu(menu, "bebidas")), ["4", "5"]);
  });

  test("nome da categoria inclui as subcategorias", () => {
    assert.deepEqual(ids(filterMenu(menu, "hamburgueres")), ["1", "2", "3"]);
  });

  test("nome da subcategoria traz apenas ela", () => {
    const result = filterMenu(menu, "vegetarianos");
    assert.deepEqual(result.categories.map((c) => c.id), ["h"]);
    assert.deepEqual(ids(result), ["3"]);
  });

  test("remove categorias sem resultado", () => {
    assert.deepEqual(filterMenu(menu, "limonada").categories.map((c) => c.id), ["b"]);
  });

  test("filtra produtos fora de categorias", () => {
    assert.deepEqual(filterMenu(menu, "brinde").looseProducts.map((p) => p.id), ["9"]);
    assert.deepEqual(filterMenu(menu, "duplo").looseProducts, []);
  });
});
