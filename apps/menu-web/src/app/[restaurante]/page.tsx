import { notFound } from "next/navigation";

import { menuRepository } from "@/data";
import { PresentationScreen } from "@/features/menu/components/PresentationScreen";
import { getOpeningStatus, venueNow } from "@/features/menu/domain/restaurant";

export const dynamic = "force-dynamic";

export default async function PresentationPage({ params }: PageProps<"/[restaurante]">) {
  const { restaurante } = await params;
  const profile = await menuRepository.getRestaurant(restaurante);
  if (!profile) notFound();

  return (
    <PresentationScreen
      profile={profile}
      status={getOpeningStatus(profile.store.hours, venueNow(profile.presentation.timeZone))}
    />
  );
}
