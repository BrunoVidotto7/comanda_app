import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { countLabel, stripAccents } from "./text.ts";

describe("stripAccents", () => {
  test("removes accents and keeps the other characters", () => {
    assert.equal(stripAccents("Praça Hambúrguer São João"), "Praca Hamburguer Sao Joao");
  });
});

describe("countLabel", () => {
  test("uses the singular only for one", () => {
    assert.equal(countLabel(1, "item", "itens"), "1 item");
    assert.equal(countLabel(0, "item", "itens"), "0 itens");
    assert.equal(countLabel(12, "item", "itens"), "12 itens");
  });
});
