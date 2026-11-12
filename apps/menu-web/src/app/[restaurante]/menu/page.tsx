import { notFound } from "next/navigation";

import { MenuBrowser } from "@/features/menu/components/MenuBrowser";
import { restaurantSummary } from "@/features/menu/domain/restaurant";
import { loadMenu } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

export default async function MenuPage({ params }: PageProps<"/[restaurante]/menu">) {
  const { restaurante } = await params;
  const loaded = await loadMenu(restaurante);
  if (!loaded) notFound();

  return <MenuBrowser menu={loaded.menu} restaurant={restaurantSummary(loaded.profile)} />;
}
