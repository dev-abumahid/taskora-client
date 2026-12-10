import { ActivityBreakdownCards } from "@/components/provider-overview/activity-breakdown-cards";
import { OverviewKpiCards } from "@/components/provider-overview/overview-kpi-cards";
import { ProfileCompletenessBanner } from "@/components/provider-overview/profile-completeness-banner";
import { RecentBookingsCard } from "@/components/provider-overview/recent-bookings-card";
import { RecentFeedCard } from "@/components/provider-overview/recent-feed-card";
import { RequireAuth } from "@/components/shared/require-auth";
import { Button } from "@/components/ui/button";
import { useGetMyBidCountsQuery } from "@/redux/apis/bid.api";
import { useGetMyBookingsInfiniteQuery } from "@/redux/apis/booking.api";
import { useGetPaymentSummaryQuery } from "@/redux/apis/payment.api";
import { useGetProviderCompletenessQuery } from "@/redux/apis/provider-settings.api";
import {
  useGetMyServiceCountsQuery,
  useGetProviderFeedInfiniteQuery,
} from "@/redux/apis/provider.api";
import { useGetWalletSummaryQuery } from "@/redux/apis/wallet.api";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { Newspaper, Settings } from "lucide-react";
import { Link } from "react-router";

function ProviderOverviewContent() {
  const name = useAppSelector((s) => s.auth.name);
  const firstName = name.trim().split(/\s+/)[0];

  const { data: completeness } = useGetProviderCompletenessQuery();
  const { data: paymentSummary, isLoading: loadingPayment } =
    useGetPaymentSummaryQuery();
  const { data: walletSummary, isLoading: loadingWallet } =
    useGetWalletSummaryQuery();
  const { data: serviceCountsRes, isLoading: loadingServices } =
    useGetMyServiceCountsQuery();
  const { data: bidCountsRes, isLoading: loadingBids } =
    useGetMyBidCountsQuery();
  const { data: bookingsPages, isLoading: loadingBookings } =
    useGetMyBookingsInfiniteQuery(undefined);
  const { data: feedPages, isLoading: loadingFeed } =
    useGetProviderFeedInfiniteQuery({});

  const bookings = bookingsPages?.pages.flatMap((page) => page.items) ?? [];
  const feedJobs = feedPages?.pages.flatMap((page) => page.items) ?? [];

  const isKpiLoading =
    loadingPayment || loadingWallet || loadingServices || loadingBids;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-foreground">
            {firstName ? `Welcome back, ${firstName}` : "Provider Overview"}
          </h1>
          <p className="text-sm text-muted-foreground">
            Here is a summary of your earnings, active services, bids, and open
            jobs.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <Button asChild variant="outline">
            <Link to="/dashboard/provider/setting">
              <Settings className="size-4" aria-hidden />
              Account Settings
            </Link>
          </Button>
          <Button asChild>
            <Link to={PATHS.providerFeed}>
              <Newspaper className="size-4" aria-hidden />
              Browse Jobs
            </Link>
          </Button>
        </div>
      </div>

      <ProfileCompletenessBanner completeness={completeness} />

      <OverviewKpiCards
        paymentSummary={paymentSummary}
        walletSummary={walletSummary}
        serviceCounts={serviceCountsRes?.data}
        bidCounts={bidCountsRes?.data}
        isLoading={isKpiLoading}
      />

      <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
        <RecentBookingsCard bookings={bookings} isLoading={loadingBookings} />
        <RecentFeedCard jobs={feedJobs} isLoading={loadingFeed} />
      </div>

      <ActivityBreakdownCards
        serviceCounts={serviceCountsRes?.data}
        bidCounts={bidCountsRes?.data}
      />
    </div>
  );
}

/** Provider dashboard overview aggregating live earnings, wallet, services, bids, bookings, and feed jobs. */
export default function ProviderOverviewPage() {
  return (
    <RequireAuth>
      <ProviderOverviewContent />
    </RequireAuth>
  );
}
