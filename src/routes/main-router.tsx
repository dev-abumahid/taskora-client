import type { RouteHandle } from "@/components/shared/dashboard-breadcrumb";
import ProviderMyBidPage from "@/dashboard/provider/provider-my-bid";
import ProviderFeedPage from "@/dashboard/provider/provider-feed";
import ProviderBookingsPage from "@/dashboard/provider/provider-bookings";
import ProviderMyServicePage from "@/dashboard/provider/provider-my-service";
import ProviderOverviewPage from "@/dashboard/provider/provider-overview";
import DashboardLayout from "@/layouts/dashboard-layout";
import MainLayout from "@/layouts/main-layout";
import CategoryPage from "@/pages/category";
import HomePage from "@/pages/home-page";
import { createBrowserRouter } from "react-router";
import ErrorPage from "../pages/error-page";
import ServicesPage from "@/pages/services";
import HowItWorkPage from "@/pages/how-it-work";
import ReferralPage from "@/pages/referral";
import BlogPage from "@/pages/blog";
import HelpCenterPage from "@/pages/help-center";
import TrustSafetyPage from "@/pages/trust-safety";
import FaqPage from "@/pages/faq";
import ContactUsPage from "@/pages/contact-us";
import TermsOfServicePage from "@/pages/terms-service";
import AboutUsPage from "@/pages/about-us";
import GstInformationPage from "@/pages/gst-information";
import PrivacyPolicyPage from "@/pages/privacy-policy";
import InsuranceProtection from "@/pages/insurance-protection";
import BecomeProviderPage from "@/pages/become-provider";
import LoginPage from "@/pages/auth/login";
import SignupPage from "@/pages/auth/signup";
import AuthCallbackPage from "@/pages/auth/auth-callback";
import ProviderFeedDetailsPage from "@/dashboard/provider/provider-feed-details";
import ProviderChatPage from "@/dashboard/provider/provider-chat";

export const mainRouter = createBrowserRouter([
  {
    path: "/",
    element: <MainLayout />,
    errorElement: <ErrorPage />,
    children: [
      {
        index: true,
        element: <HomePage />,
      },
      {
        path: "/categories",
        element: <CategoryPage />,
      },
      {
        path: "/browse-services",
        element: <ServicesPage />,
      },
      {
        path: "/how-it-works",
        element: <HowItWorkPage />,
      },
      {
        path: "/referral-program",
        element: <ReferralPage />,
      },
      {
        path: "/blog",
        element: <BlogPage />,
      },
      {
        path: "/help-centre",
        element: <HelpCenterPage />,
      },
      {
        path: "/trust-safety",
        element: <TrustSafetyPage />,
      },
      {
        path: "/faq",
        element: <FaqPage />,
      },
      {
        path: "/contact-us",
        element: <ContactUsPage />,
      },
      {
        path: "/terms-of-service",
        element: <TermsOfServicePage />,
      },
      {
        path: "/about-us",
        element: <AboutUsPage />,
      },
      {
        path: "/gst-information",
        element: <GstInformationPage />,
      },
      {
        path: "/privacy-policy",
        element: <PrivacyPolicyPage />,
      },
      {
        path: "/insurance-protection",
        element: <InsuranceProtection />,
      },
      {
        path: "/become-provider",
        element: <BecomeProviderPage />,
      },
    ],
  },
  {
    path: "/login",
    element: <LoginPage />,
    errorElement: <ErrorPage />,
  },
  {
    path: "/signup",
    element: <SignupPage />,
    errorElement: <ErrorPage />,
  },
  {
    path: "/auth/callback",
    element: <AuthCallbackPage />,
    errorElement: <ErrorPage />,
  },
  {
    path: "/dashboard",
    element: <DashboardLayout />,
    errorElement: <ErrorPage />,
    children: [
      {
        path: "provider",
        handle: { title: "Dashboard" } satisfies RouteHandle,
        children: [
          {
            index: true,
            element: <ProviderOverviewPage />,
          },
          {
            path: "feed",
            handle: { title: "Feed" } satisfies RouteHandle,
            element: <ProviderFeedPage />,
          },
          {
            path: "feed/:id",
            handle: { title: "Service Details" } satisfies RouteHandle,
            element: <ProviderFeedDetailsPage />,
          },
          {
            path: "bid",
            handle: { title: "My Bids" } satisfies RouteHandle,
            element: <ProviderMyBidPage />,
          },
          {
            path: "booking",
            handle: { title: "Bookings" } satisfies RouteHandle,
            element: <ProviderBookingsPage />,
          },
          {
            path: "service",
            handle: { title: "My Services" } satisfies RouteHandle,
            element: <ProviderMyServicePage />,
          },
          {
            path: "message",
            handle: { title: "Messages" } satisfies RouteHandle,
            children: [
              { index: true, element: <ProviderChatPage /> },
              { path: ":conversationId", element: <ProviderChatPage /> },
              // warning-threads/:conversationId, support-tickets/:conversationId
              {
                path: ":segment/:conversationId",
                element: <ProviderChatPage />,
              },
            ],
          },
        ],
      },
    ],
  },
]);
