import type { Metadata } from "next";
import { notFound } from "next/navigation";

import { PresentationScreen } from "@/features/menu/components/PresentationScreen";
import { presentationPageInfo } from "@/features/menu/domain/page-info";
import { getOpeningStatus, restaurantSummary, venueNow } from "@/features/menu/domain/restaurant";
import { loadRestaurant } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

export async function generateMetadata({ params }: PageProps<"/[restaurante]">): Promise<Metadata> {
  const profile = await loadRestaurant((await params).restaurante);
  return profile ? presentationPageInfo(restaurantSummary(profile)) : {};
}

export default async function PresentationPage({ params }: PageProps<"/[restaurante]">) {
  const { restaurante } = await params;
  const profile = await loadRestaurant(restaurante);
  if (!profile) notFound();

  return (
    <PresentationScreen
      profile={profile}
      status={getOpeningStatus(profile.store.hours, venueNow(profile.presentation.timeZone))}
    />
  );
}
