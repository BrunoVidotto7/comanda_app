import type { IHours } from "../../../data/contracts.ts";
import { isWithinWindow } from "./time-window.ts";

export type OpeningStatus = { open: true; closesAt: string } | { open: false };

const NOT_APPLICABLE = 0;
const stripAccents = (text: string) => text.normalize("NFD").replace(/[̀-ͯ]/g, "");

/** Date whose local fields match the restaurant's clock. Without a time zone, keeps the given instant. */
export function venueNow(timeZone: string | null, now: Date = new Date()): Date {
  return timeZone ? new Date(now.toLocaleString("en-US", { timeZone })) : now;
}

/** In the Models, `IHours.day` goes from 1 (Sunday) to 7 (Saturday). */
export function getOpeningStatus(hours: IHours[] | null | undefined, now: Date): OpeningStatus | null {
  if (!hours?.length) return null;
  const current = hours
    .filter((h) => h.opening !== NOT_APPLICABLE && h.seat !== NOT_APPLICABLE)
    .find((h) => isWithinWindow(now, h.day - 1, h.open, h.close));
  return current ? { open: true, closesAt: current.close.slice(0, 5) } : { open: false };
}

const CONNECTIVES = new Set(["da", "de", "do", "das", "dos", "e"]);

export function restaurantInitials(name: string): string {
  return name
    .split(/\s+/)
    .filter((word) => !CONNECTIVES.has(word.toLowerCase()))
    .slice(0, 2)
    .map((word) => word[0].toUpperCase())
    .join("");
}

export function restaurantHandle(name: string): string {
  return stripAccents(name).toLowerCase().replace(/[^a-z0-9]/g, "");
}

const priceFormatter = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });

export const formatPrice = (value: number) => priceFormatter.format(value);
