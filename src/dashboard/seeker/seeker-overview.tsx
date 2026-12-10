import { ActiveBiddingsCard } from "@/components/seeker-overview/active-biddings-card";
import { PaymentsDueBanner } from "@/components/seeker-overview/payments-due-banner";
import { SeekerActivityBreakdownCards } from "@/components/seeker-overview/seeker-activity-breakdown-cards";
import { SeekerKpiCards } from "@/components/seeker-overview/seeker-kpi-cards";
import { SeekerRecentBookingsCard } from "@/components/seeker-overview/seeker-recent-bookings-card";
import { Button } from "@/components/ui/button";
import { useGetMyBookingsInfiniteQuery } from "@/redux/apis/booking.api";
import {
  useGetFavouriteProvidersInfiniteQuery,
  useGetMyPaymentCountsQuery,
  useGetMyRequestCountsQuery,
  useGetMyRequestsInfiniteQuery,
} from "@/redux/apis/seeker.api";
import { useGetWalletSummaryQuery } from "@/redux/apis/wallet.api";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { PlusCircle, Settings } from "lucide-react";
import { Link } from "react-router";

function SeekerOverviewContent() {
  const name = useAppSelector((s) => s.auth.name);
  const firstName = name.trim().split(/\s+/)[0];

  const { data: requestCountsRes, isLoading: loadingRequestCounts } =
    useGetMyRequestCountsQuery();
  const { data: paymentCountsRes, isLoading: loadingPaymentCounts } =
    useGetMyPaymentCountsQuery();
  const { data: walletSummary, isLoading: loadingWallet } =
    useGetWalletSummaryQuery();
  const { data: biddingPages, isLoading: loadingBiddings } =
    useGetMyRequestsInfiniteQuery({ status: "bidding" });
  const { data: bookingsPages, isLoading: loadingBookings } =
    useGetMyBookingsInfiniteQuery(undefined);
  const { data: favouritesPages } = useGetFavouriteProvidersInfiniteQuery({});

  const biddingRequests =
    biddingPages?.pages.flatMap((page) => page.data.items) ?? [];
  const activeBiddingTotal =
    biddingPages?.pages[0]?.data?.total ?? biddingRequests.length;
  const totalBidsReceived = biddingRequests.reduce(
    (sum, item) => sum + (item.bidCount ?? 0),
    0,
  );
  const bookings = bookingsPages?.pages.flatMap((page) => page.items) ?? [];
  const favouritesCount = favouritesPages?.pages[0]?.data?.total;

  const isKpiLoading =
    loadingRequestCounts ||
    loadingPaymentCounts ||
    loadingWallet ||
    loadingBiddings;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-foreground">
            {firstName ? `Welcome back, ${firstName}` : "Seeker Overview"}
          </h1>
          <p className="text-sm text-muted-foreground">
            Here is a summary of your posted requests, active biddings,
            bookings, and rewards.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <Button asChild variant="outline">
            <Link to={PATHS.seekerSettings}>
              <Settings className="size-4" aria-hidden />
              Account Settings
            </Link>
          </Button>
          <Button asChild>
            <Link to={PATHS.postTask}>
              <PlusCircle className="size-4" aria-hidden />
              Post a Task
            </Link>
          </Button>
        </div>
      </div>

      <PaymentsDueBanner dueCount={paymentCountsRes?.data?.due ?? 0} />

      <SeekerKpiCards
        requestCounts={requestCountsRes?.data}
        paymentCounts={paymentCountsRes?.data}
        walletSummary={walletSummary}
        activeBiddingTotal={activeBiddingTotal}
        totalBidsReceived={totalBidsReceived}
        isLoading={isKpiLoading}
      />

      <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
        <ActiveBiddingsCard
          requests={biddingRequests}
          isLoading={loadingBiddings}
        />
        <SeekerRecentBookingsCard
          bookings={bookings}
          isLoading={loadingBookings}
        />
      </div>

      <SeekerActivityBreakdownCards
        requestCounts={requestCountsRes?.data}
        paymentCounts={paymentCountsRes?.data}
        favouritesCount={favouritesCount}
      />
    </div>
  );
}

/** Seeker dashboard overview aggregating requests, active biddings, bookings, payments, and rewards. */
export default function SeekerOverViewPage() {
  return <SeekerOverviewContent />;
}
