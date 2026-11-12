import assert from "node:assert/strict";
import { describe, test } from "node:test";

import type { IHours } from "../../../data/contracts.ts";
import type { RestaurantProfile } from "../../../data/menu-repository.ts";
import {
  formatPrice,
  getOpeningStatus,
  restaurantHandle,
  restaurantInitials,
  restaurantSummary,
  venueNow,
} from "./restaurant.ts";

const hour = (day: number, open: string, close: string, extra: Partial<IHours> = {}): IHours => ({
  day,
  open: `${open}:00.000`,
  close: `${close}:00.000`,
  ...extra,
});

// 2026-11-09 is a Monday, which the Models number as day 2.
const mondayAt = (hours: number, minutes = 0) => new Date(2026, 10, 9, hours, minutes);

describe("getOpeningStatus", () => {
  test("reports open and the closing time", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00")], mondayAt(12)), { open: true, closesAt: "22:00" });
  });

  test("reports closed outside the hours", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00")], mondayAt(23)), { open: false });
  });

  test("uses the Models day numbering, with Sunday as 1", () => {
    assert.deepEqual(getOpeningStatus([hour(1, "11:00", "22:00")], mondayAt(12)), { open: false });
  });

  test("returns null when there are no hours", () => {
    assert.equal(getOpeningStatus([], mondayAt(12)), null);
    assert.equal(getOpeningStatus(null, mondayAt(12)), null);
  });

  test("ignores a row that does not describe opening", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00", { opening: 0 })], mondayAt(12)), { open: false });
  });

  test("ignores a row that does not apply to seated customers", () => {
    assert.deepEqual(getOpeningStatus([hour(2, "11:00", "22:00", { seat: 0 })], mondayAt(12)), { open: false });
  });

  test("considers a window crossing midnight that started the day before", () => {
    const tuesdayEarly = new Date(2026, 10, 10, 1, 0);
    assert.deepEqual(getOpeningStatus([hour(2, "18:00", "02:00")], tuesdayEarly), { open: true, closesAt: "02:00" });
  });
});

describe("venueNow", () => {
  test("converts to the restaurant's local clock", () => {
    const now = venueNow("America/Sao_Paulo", new Date("2026-11-09T15:30:00Z"));
    assert.equal(now.getHours(), 12);
    assert.equal(now.getMinutes(), 30);
    assert.equal(now.getDay(), 1);
  });

  test("keeps the instant when no time zone is given", () => {
    const instant = new Date("2026-11-09T15:30:00Z");
    assert.equal(venueNow(null, instant).getTime(), instant.getTime());
  });
});

describe("restaurant identification", () => {
  test("builds the name initials", () => {
    assert.equal(restaurantInitials("Chill Burger"), "CB");
    assert.equal(restaurantInitials("Bar da Praça"), "BP");
    assert.equal(restaurantInitials("Abigail"), "A");
  });

  test("builds the profile name without spaces or accents", () => {
    assert.equal(restaurantHandle("Bar da Praça"), "bardapraca");
  });
});

describe("formatPrice", () => {
  const normalized = (value: string) => value.replace(/\s/g, " ");

  test("formats in reais", () => {
    assert.equal(normalized(formatPrice(9.5)), "R$ 9,50");
  });

  test("shows no rounding error", () => {
    assert.equal(normalized(formatPrice(0.1 + 0.2)), "R$ 0,30");
  });
});

describe("restaurantSummary", () => {
  const profile = (locationName: string | undefined): RestaurantProfile => ({
    id: "bar-da-praca",
    store: { locationName } as RestaurantProfile["store"],
    presentation: { tagline: "Petiscos", logoUrl: "/mock/logo.png", coverUrl: null, timeZone: null },
  });

  test("derives the name, handle and initials from the profile", () => {
    assert.deepEqual(restaurantSummary(profile("Bar da Praça")), {
      id: "bar-da-praca",
      name: "Bar da Praça",
      handle: "bardapraca",
      initials: "BP",
      tagline: "Petiscos",
      logoUrl: "/mock/logo.png",
    });
  });

  test("falls back to a generic name when the store has none", () => {
    assert.equal(restaurantSummary(profile(undefined)).name, "Cardápio");
  });
});
