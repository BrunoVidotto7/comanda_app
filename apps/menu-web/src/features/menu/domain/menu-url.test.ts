import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { cameFromMenu, menuHref, productHref, withParam } from "./menu-url.ts";

describe("menuHref", () => {
  test("points to the menu without a query when there are no filters", () => {
    assert.equal(menuHref("chill-burger", {}), "/chill-burger/menu");
  });

  test("keeps category, mode and search, and drops other parameters", () => {
    const href = menuHref("chill-burger", { categoria: "B", modo: "lista", busca: "suco", voltar: "1", outro: "x" });
    assert.equal(href, "/chill-burger/menu?categoria=B&modo=lista&busca=suco");
  });

  test("ignores repeated or empty values", () => {
    assert.equal(menuHref("chill-burger", { categoria: ["A", "B"], busca: "" }), "/chill-burger/menu");
  });

  test("accepts URLSearchParams", () => {
    assert.equal(menuHref("bar-da-praca", new URLSearchParams("modo=feed")), "/bar-da-praca/menu?modo=feed");
  });
});

describe("productHref", () => {
  test("keeps the current filters and marks that the visitor came from the menu", () => {
    const href = productHref("chill-burger", { id: "1001", type: "ITEM" }, new URLSearchParams("categoria=B"));
    assert.equal(href, "/chill-burger/menu/item-1001?categoria=B&voltar=1");
  });
});

describe("cameFromMenu", () => {
  test("is true only with the marker set by productHref", () => {
    assert.equal(cameFromMenu({ voltar: "1" }), true);
    assert.equal(cameFromMenu({ voltar: "0" }), false);
    assert.equal(cameFromMenu({}), false);
  });
});

describe("withParam", () => {
  test("sets, replaces and removes a parameter", () => {
    assert.equal(withParam("", "modo", "feed"), "modo=feed");
    assert.equal(withParam("?modo=feed&busca=x", "modo", "lista"), "modo=lista&busca=x");
    assert.equal(withParam("?modo=feed&busca=x", "busca", null), "modo=feed");
  });
});
