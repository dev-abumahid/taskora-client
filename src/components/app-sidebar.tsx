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
  ChartNoAxesCombined,
  ClipboardPen,
  Component,
  CreditCard,
  CreditCardCheck,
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
  ShieldCheck,
  UserGroup,
  UsersRound,
  UsersRoundCollaboration,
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
      url: "/dashboard/message",
      icon: <Mail />,
    },
    {
      title: "Notification",
      url: "/dashboard/notification",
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
      url: "/dashboard/seeker/setting",
      icon: <Settings />,
    },
    {
      title: "Report",
      url: "/dashboard/report",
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
      url: "/dashboard/message",
      icon: <Mail />,
    },
    {
      title: "Notification",
      url: "/dashboard/notification",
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
      url: "/dashboard/report",
      icon: <Flag />,
    },
  ],
  admin: [
    {
      title: "Dashboard",
      url: "/dashboard/admin",
      icon: <LayoutPanelLeft />,
    },
    {
      title: "Seekers",
      url: "/dashboard/admin/seekers",
      icon: <UserGroup />,
    },
    {
      title: "Providers",
      url: "/dashboard/admin/providers",
      icon: <UserGroup />,
    },
    {
      title: "Verify",
      url: "#",
      icon: <ShieldCheck />,
      items: [
        {
          title: "Verification",
          url: "/dashboard/admin/verification",
        },
        {
          title: "Certification",
          url: "/dashboard/admin/certification",
        },
      ],
    },
    {
      title: "Messages",
      url: "/dashboard/admin/messages",
      icon: <Mail />,
    },
    {
      title: "Payments",
      url: "/dashboard/admin/payments",
      icon: <CreditCardCheck />,
    },
    {
      title: "Categories",
      url: "/dashboard/admin/categories",
      icon: <Component />,
    },
    {
      title: "Blogs",
      url: "/dashboard/admin/blogs",
      icon: <Newspaper />,
    },
    {
      title: "Reports",
      url: "/dashboard/admin/reports",
      icon: <ChartNoAxesCombined />,
    },
    {
      title: "Referral Program",
      url: "#",
      icon: <UsersRoundCollaboration />,
      items: [
        {
          title: "Overview",
          url: "/dashboard/admin/referral/overview",
        },
        {
          title: "Referrals",
          url: "/dashboard/admin/referral/list",
        },
        {
          title: "Rewards",
          url: "/dashboard/admin/referral/rewards",
        },
        {
          title: "Fraud Flags",
          url: "/dashboard/admin/referral/fraud-flags",
        },
        {
          title: "Settings",
          url: "/dashboard/admin/referral/settings",
        },
      ],
    },
    {
      title: "Setting",
      url: "/dashboard/admin/setting",
      icon: <Settings />,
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
                : role == "admin"
                  ? data?.admin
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
