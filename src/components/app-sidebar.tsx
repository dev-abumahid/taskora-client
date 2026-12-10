import * as React from "react";

import { NavMain } from "@/components/nav-main";
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarHeader,
  SidebarMenuButton,
  SidebarRail,
} from "@/components/ui/sidebar";
import { useLogout } from "@/hooks/use-logout";
import { useAppSelector } from "@/redux/hooks";
import {
  Bell,
  ClipboardPen,
  CreditCard,
  Flag,
  Hammer,
  HandCoins,
  Heart,
  LayoutPanelLeft,
  LogOut,
  Mail,
  Newspaper,
  NotebookText,
  Settings,
  UsersRound,
  Wallet,
  WrenchOff,
} from "lucide-react";
import { Link } from "react-router";

// This is sample data.
const data = {
  seeker: [
    {
      title: "Overview",
      url: "/dashboard/seeker",
      icon: <LayoutPanelLeft />,
    },
    {
      title: "Requested Services",
      url: "/dashboard/seeker/requested-service",
      icon: <ClipboardPen />,
    },
    {
      title: "Active Biddings",
      url: "/dashboard/seeker/active-bidding",
      icon: <Hammer />,
    },
    {
      title: "My Bookings",
      url: "/dashboard/seeker/my-booking",
      icon: <NotebookText />,
    },
    {
      title: "Messages",
      url: "/dashboard/seeker/message",
      icon: <Mail />,
    },
    {
      title: "Notification",
      url: "/dashboard/seeker/notification",
      icon: <Bell />,
    },
    {
      title: "Payment",
      url: "/dashboard/seeker/payment",
      icon: <CreditCard />,
    },
    {
      title: "Rewards & Wallet",
      url: "/dashboard/seeker/reward",
      icon: <Wallet />,
    },
    {
      title: "Favorite",
      url: "/dashboard/seeker/favorite",
      icon: <Heart />,
    },
    {
      title: "Account Setting",
      url: "/dashboard/seeker/settin",
      icon: <Settings />,
    },
    {
      title: "Report",
      url: "/dashboard/seeker/report",
      icon: <Flag />,
    },
  ],
  provider: [
    {
      title: "Overview",
      url: "/dashboard/provider",
      icon: <LayoutPanelLeft />,
    },
    {
      title: "Feed",
      url: "/dashboard/provider/feed",
      icon: <Newspaper />,
    },
    {
      title: "My Bids",
      url: "/dashboard/provider/bid",
      icon: <Hammer />,
    },
    {
      title: "Bookings",
      url: "/dashboard/provider/booking",
      icon: <NotebookText />,
    },
    {
      title: "My Services",
      url: "/dashboard/provider/service",
      icon: <WrenchOff />,
    },
    {
      title: "Refund Requests",
      url: "/dashboard/provider/refund",
      icon: <HandCoins />,
    },
    {
      title: "Messages",
      url: "/dashboard/provider/message",
      icon: <Mail />,
    },
    {
      title: "Notification",
      url: "/dashboard/provider/notification",
      icon: <Bell />,
    },
    {
      title: "Payment",
      url: "/dashboard/provider/payment",
      icon: <CreditCard />,
    },
    {
      title: "Referral Program",
      url: "#",
      icon: <UsersRound />,
      items: [
        {
          title: "Rewards & Referrals",
          url: "/dashboard/provider/referral",
        },
        {
          title: "Wallet",
          url: "/dashboard/provider/wallet",
        },
      ],
    },
    {
      title: "Account Setting",
      url: "/dashboard/provider/setting",
      icon: <Settings />,
    },
    {
      title: "Report",
      url: "/dashboard/provider/report",
      icon: <Flag />,
    },
  ],
};

export function AppSidebar({ ...props }: React.ComponentProps<typeof Sidebar>) {
  const { signOut, isLoading } = useLogout();
  const { role } = useAppSelector((state) => state.auth);
  return (
    <Sidebar collapsible="icon" {...props}>
      <SidebarHeader>
        <Link to="/">
          <img
            src="/logo.svg"
            alt="Logo"
            className="group-data-[collapsible=icon]:hidden"
          />
          <img
            src="/logo_mini.png"
            alt="Logo"
            className="hidden group-data-[collapsible=icon]:block"
          />
        </Link>
      </SidebarHeader>
      <SidebarContent>
        <NavMain
          items={
            role == "provider"
              ? data?.provider
              : role == "seeker"
                ? data?.seeker
                : []
          }
        />
      </SidebarContent>
      <SidebarFooter>
        <SidebarMenuButton
          tooltip="Logout"
          disabled={isLoading}
          onClick={() => void signOut()}
          className="cursor-pointer text-destructive hover:bg-destructive/10 hover:text-destructive"
        >
          <LogOut />
          <span>{isLoading ? "Logging out..." : "Logout"}</span>
        </SidebarMenuButton>
      </SidebarFooter>
      <SidebarRail />
    </Sidebar>
  );
}
