import assert from "node:assert/strict";
import { describe, test } from "node:test";

import type { IHours } from "../../../data/contracts.ts";
import { formatPrice, getOpeningStatus, restaurantHandle, restaurantInitials, venueNow } from "./restaurant.ts";

const hour = (day: number, open: string, close: string, extra: Partial<IHours> = {}): IHours => ({
  day,
  open: `${open}:00.000`,
  close: `${close}:00.000`,
  ...extra,
});

// 2026-11-09 é uma segunda-feira, que os Models numeram como dia 2.
const mondayAt = (hours: number, minutes = 0) => new Date(2026, 10, 9, hours, minutes);

describe("getOpeningStatus", () => {
  test("indica aberto e o horário de fechamento", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00")], mondayAt(12)), { open: true, closesAt: "22:00" });
  });

  test("indica fechado fora do horário", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00")], mondayAt(23)), { open: false });
  });

  test("usa a numeração de dias dos Models, com domingo igual a 1", () => {
    assert.deepEqual(getOpeningStatus([hour(1, "11:00", "22:00")], mondayAt(12)), { open: false });
  });

  test("retorna null quando não há horários", () => {
    assert.equal(getOpeningStatus([], mondayAt(12)), null);
    assert.equal(getOpeningStatus(null, mondayAt(12)), null);
  });

  test("ignora linha que não descreve abertura", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00", { opening: 0 })], mondayAt(12)), { open: false });
  });

  test("ignora linha que não vale para clientes sentados", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00", { seat: 0 })], mondayAt(12)), { open: false });
  });

  test("considera janela que atravessa a meia-noite iniciada no dia anterior", () => {
    const tuesdayEarly = new Date(2026, 10, 10, 1, 0);
    assert.deepEqual(getOpeningStatus([hour(2, "18:00", "02:00")], tuesdayEarly), { open: true, closesAt: "02:00" });
  });
});

describe("venueNow", () => {
  test("converte para o relógio local do restaurante", () => {
    const now = venueNow("America/Sao_Paulo", new Date("2026-11-09T15:30:00Z"));
    assert.equal(now.getHours(), 12);
    assert.equal(now.getMinutes(), 30);
    assert.equal(now.getDay(), 1);
  });

  test("mantém o instante quando não há fuso informado", () => {
    const instant = new Date("2026-11-09T15:30:00Z");
    assert.equal(venueNow(null, instant).getTime(), instant.getTime());
  });
});

describe("identificação do restaurante", () => {
  test("gera as iniciais do nome", () => {
    assert.equal(restaurantInitials("Chill Burger"), "CB");
    assert.equal(restaurantInitials("Bar da Praça"), "BP");
    assert.equal(restaurantInitials("Abigail"), "A");
  });

  test("gera o nome de perfil sem espaços nem acentos", () => {
    assert.equal(restaurantHandle("Bar da Praça"), "bardapraca");
  });
});

describe("formatPrice", () => {
  const normalized = (value: string) => value.replace(/\s/g, " ");

  test("formata em reais", () => {
    assert.equal(normalized(formatPrice(9.5)), "R$ 9,50");
  });

  test("não exibe erro de arredondamento", () => {
    assert.equal(normalized(formatPrice(0.1 + 0.2)), "R$ 0,30");
  });
});
