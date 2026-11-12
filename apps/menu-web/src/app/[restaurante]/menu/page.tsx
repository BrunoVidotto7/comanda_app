import type { Metadata } from "next";
import { notFound } from "next/navigation";

import { MenuBrowser } from "@/features/menu/components/MenuBrowser";
import { menuPageInfo } from "@/features/menu/domain/page-info";
import { restaurantSummary } from "@/features/menu/domain/restaurant";
import { loadMenu, loadRestaurant } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

export async function generateMetadata({ params }: PageProps<"/[restaurante]/menu">): Promise<Metadata> {
  const profile = await loadRestaurant((await params).restaurante);
  return profile ? menuPageInfo(restaurantSummary(profile)) : {};
}

export default async function MenuPage({ params }: PageProps<"/[restaurante]/menu">) {
  const { restaurante } = await params;
  const loaded = await loadMenu(restaurante);
  if (!loaded) notFound();

  return <MenuBrowser menu={loaded.menu} restaurant={restaurantSummary(loaded.profile)} />;
}
