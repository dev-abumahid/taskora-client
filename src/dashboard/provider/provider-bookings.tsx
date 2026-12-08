import { BookingList } from "@/components/provider-bookings/booking-list";
import {
  BOOKING_TABS,
  isBookingTab,
  type BookingTab,
} from "@/components/provider-bookings/booking-tabs-config";
import { RequireAuth } from "@/components/shared/require-auth";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useSearchParams } from "react-router";

function ProviderBookings() {
  const [params, setParams] = useSearchParams();
  const tabParam = params.get("tab");
  const tab: BookingTab = isBookingTab(tabParam) ? tabParam : "all";

  const setTab = (next: string) =>
    setParams(next === "all" ? {} : { tab: next }, { replace: true });

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">My Bookings</h1>
      <Tabs value={tab} onValueChange={setTab} className="gap-6">
        <TabsList className="grid h-auto w-full grid-cols-3 gap-1 rounded-xl border bg-card p-1">
          {BOOKING_TABS.map((item) => (
            <TabsTrigger
              key={item.value}
              value={item.value}
              className="h-11 rounded-lg text-base font-medium data-[state=active]:bg-accent data-[state=active]:font-semibold data-[state=active]:shadow-none dark:data-[state=active]:bg-accent"
            >
              {item.label}
            </TabsTrigger>
          ))}
        </TabsList>
        {BOOKING_TABS.map((item) => (
          <TabsContent key={item.value} value={item.value}>
            <BookingList tab={item.value} />
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}

/** The provider's bookings: All / Pending / Processed (Flutter web layout). */
export default function ProviderBookingsPage() {
  return (
    <RequireAuth>
      <ProviderBookings />
    </RequireAuth>
  );
}
