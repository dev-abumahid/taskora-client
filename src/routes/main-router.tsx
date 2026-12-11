import type { RouteHandle } from "@/components/shared/dashboard-breadcrumb";
import AdminBlogManagementPage from "@/dashboard/admin/admin-blogs-management";
import AdminCategoriesManagementPage from "@/dashboard/admin/admin-categories-management";
import AdminCertificationDetailsPage from "@/dashboard/admin/admin-certification-details";
import AdminCertificationManagementPage from "@/dashboard/admin/admin-certification-management";
import AdminMessagePage from "@/dashboard/admin/admin-message";
import AdminOverViewPage from "@/dashboard/admin/admin-overview";
import AdminPaymentsManagementPage from "@/dashboard/admin/admin-payments-management";
import AdminProviderManagementPage from "@/dashboard/admin/admin-provider-management";
import AdminProviderVerificationPage from "@/dashboard/admin/admin-provider-verification";
import AdminProviderVerificationDetailsPage from "@/dashboard/admin/admin-provider-verification-details";
import AdminReferralFraudFlagsPage from "@/dashboard/admin/admin-referral-fraud-flags";
import AdminReferralListPage from "@/dashboard/admin/admin-referral-list";
import AdminReferralOverviewPage from "@/dashboard/admin/admin-referral-overview";
import AdminReferralRewardsPage from "@/dashboard/admin/admin-referral-rewards";
import AdminReferralSettingsPage from "@/dashboard/admin/admin-referral-settings";
import AdminReportsManagementPage from "@/dashboard/admin/admin-reports-management";
import AdminSeekerManagementPage from "@/dashboard/admin/admin-seeker-management";
import AdminSettingsPage from "@/dashboard/admin/admin-settings";
import ChatPage from "@/dashboard/common/chat";
import NotificationPage from "@/dashboard/common/notification";
import ReportPage from "@/dashboard/common/report";
import ProviderBookingsPage from "@/dashboard/provider/provider-bookings";
import ProviderFeedPage from "@/dashboard/provider/provider-feed";
import ProviderFeedDetailsPage from "@/dashboard/provider/provider-feed-details";
import ProviderMyBidPage from "@/dashboard/provider/provider-my-bid";
import ProviderMyServicePage from "@/dashboard/provider/provider-my-service";
import ProviderOverviewPage from "@/dashboard/provider/provider-overview";
import ProviderPaymentPage from "@/dashboard/provider/provider-payment";
import ProviderReferralsPage from "@/dashboard/provider/provider-referrals";
import ProviderSettingsPage from "@/dashboard/provider/provider-settings";
import ProviderWalletPage from "@/dashboard/provider/provider-wallet";
import ProviderWalletTransactionsPage from "@/dashboard/provider/provider-wallet-transactions";
import SeekerActiveBiddingPage from "@/dashboard/seeker/seeker-active-bidding";
import SeekerBookingsPage from "@/dashboard/seeker/seeker-bookings";
import SeekerFavoritePage from "@/dashboard/seeker/seeker-favorite";
import SeekerOverViewPage from "@/dashboard/seeker/seeker-overview";
import SeekerPaymentPage from "@/dashboard/seeker/seeker-payment";
import SeekerPostServiceRequestPage from "@/dashboard/seeker/seeker-post-service-request";
import SeekerRequestedServicesPage from "@/dashboard/seeker/seeker-requested-services";
import SeekerServiceDetailsPage from "@/dashboard/seeker/seeker-service-details";
import SeekerSettingPage from "@/dashboard/seeker/seeker-setting";
import SeekerViewBidStatePage from "@/dashboard/seeker/seeker-view-bid-state";
import SeekerWalletPage from "@/dashboard/seeker/seeker-wallet";
import SeekerWalletTransactionsPage from "@/dashboard/seeker/seeker-wallet-transactions";
import DashboardLayout from "@/layouts/dashboard-layout";
import MainLayout from "@/layouts/main-layout";
import AboutUsPage from "@/pages/about-us";
import AuthCallbackPage from "@/pages/auth/auth-callback";
import ForgotPasswordPage from "@/pages/auth/forgot-password";
import LoginPage from "@/pages/auth/login";
import ResetPasswordPage from "@/pages/auth/reset-password";
import SignupPage from "@/pages/auth/signup";
import BecomeProviderPage from "@/pages/become-provider";
import BlogPage from "@/pages/blog";
import BlogDetailsPage from "@/pages/blog-details";
import CategoryPage from "@/pages/category";
import ContactUsPage from "@/pages/contact-us";
import FaqPage from "@/pages/faq";
import GstInformationPage from "@/pages/gst-information";
import HelpCenterPage from "@/pages/help-center";
import HomePage from "@/pages/home-page";
import HowItWorkPage from "@/pages/how-it-work";
import InsuranceProtection from "@/pages/insurance-protection";
import PrivacyPolicyPage from "@/pages/privacy-policy";
import ReferralPage from "@/pages/referral";
import ServicesPage from "@/pages/services";
import TermsOfServicePage from "@/pages/terms-service";
import TrustSafetyPage from "@/pages/trust-safety";
import { createBrowserRouter, Navigate } from "react-router";
import ErrorPage from "../pages/error-page";
import { RouteGuard } from "./route-guard";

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
        path: "/blog/:articleId",
        element: <BlogDetailsPage />,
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
      {
        path: "/seeker/post-task",
        element: <SeekerPostServiceRequestPage />,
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
    path: "/forgot-password",
    element: <ForgotPasswordPage />,
    errorElement: <ErrorPage />,
  },
  {
    path: "/auth/reset",
    element: <ResetPasswordPage />,
    errorElement: <ErrorPage />,
  },
  {
    path: "/auth/callback",
    element: <AuthCallbackPage />,
    errorElement: <ErrorPage />,
  },
  {
    path: "/dashboard",
    element: (
      <RouteGuard>
        <DashboardLayout />
      </RouteGuard>
    ),
    errorElement: <ErrorPage />,
    children: [
      {
        path: "provider",
        element: <RouteGuard allowedRoles={["provider"]} />,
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
            path: "payment",
            handle: { title: "Payments" } satisfies RouteHandle,
            element: <ProviderPaymentPage />,
          },
          {
            path: "referral",
            handle: { title: "My Referrals" } satisfies RouteHandle,
            element: <ProviderReferralsPage />,
          },
          {
            path: "referral/transactions",
            handle: { title: "Transactions" } satisfies RouteHandle,
            element: <ProviderWalletTransactionsPage />,
          },
          {
            path: "wallet",
            handle: { title: "My Wallet" } satisfies RouteHandle,
            element: <ProviderWalletPage />,
          },
          {
            path: "setting",
            handle: { title: "Settings" } satisfies RouteHandle,
            element: <ProviderSettingsPage />,
          },
        ],
      },
      {
        path: "seeker",
        element: <RouteGuard allowedRoles={["seeker"]} />,
        handle: { title: "Dashboard" } satisfies RouteHandle,
        children: [
          {
            index: true,
            element: <SeekerOverViewPage />,
          },
          {
            path: "requested-service",
            handle: { title: "Requested Services" } satisfies RouteHandle,
            element: <SeekerRequestedServicesPage />,
          },
          {
            path: "requested-service/:jobId",
            handle: { title: "Service Details" } satisfies RouteHandle,
            element: <SeekerServiceDetailsPage />,
          },
          {
            path: "active-bidding",
            handle: { title: "Active Biddings" } satisfies RouteHandle,
            element: <SeekerActiveBiddingPage />,
          },
          {
            path: "active-bidding/:jobId/bids",
            handle: { title: "Bids" } satisfies RouteHandle,
            element: <SeekerViewBidStatePage />,
          },
          {
            path: "my-booking",
            handle: { title: "My Bookings" } satisfies RouteHandle,
            element: <SeekerBookingsPage />,
          },
          {
            path: "payment",
            handle: { title: "Payments" } satisfies RouteHandle,
            element: <SeekerPaymentPage />,
          },
          {
            path: "reward",
            handle: { title: "Rewards & Wallets" } satisfies RouteHandle,
            element: <SeekerWalletPage />,
          },
          {
            path: "reward/transactions",
            handle: { title: "Transactions" } satisfies RouteHandle,
            element: <SeekerWalletTransactionsPage />,
          },
          {
            path: "favorite",
            handle: { title: "Favorites" } satisfies RouteHandle,
            element: <SeekerFavoritePage />,
          },
          {
            path: "setting",
            handle: { title: "Settings" } satisfies RouteHandle,
            element: <SeekerSettingPage />,
          },
        ],
      },
      {
        path: "admin",
        element: <RouteGuard allowedRoles={["admin"]} />,
        handle: { title: "Dashboard" } satisfies RouteHandle,
        children: [
          {
            index: true,
            element: <AdminOverViewPage />,
          },
          {
            path: "seekers",
            handle: { title: "Seekers" } satisfies RouteHandle,
            element: <AdminSeekerManagementPage />,
          },
          {
            path: "providers",
            handle: { title: "Providers" } satisfies RouteHandle,
            element: <AdminProviderManagementPage />,
          },
          {
            path: "verification",
            handle: { title: "Provider Verification" } satisfies RouteHandle,
            element: <AdminProviderVerificationPage />,
          },
          {
            path: "verification/:providerId",
            handle: { title: "Verification Details" } satisfies RouteHandle,
            element: <AdminProviderVerificationDetailsPage />,
          },
          {
            path: "certification",
            handle: { title: "Certification" } satisfies RouteHandle,
            element: <AdminCertificationManagementPage />,
          },
          {
            path: "certification/:providerId",
            handle: { title: "Certification Details" } satisfies RouteHandle,
            element: <AdminCertificationDetailsPage />,
          },
          {
            path: "messages",
            handle: { title: "Messages" } satisfies RouteHandle,
            children: [
              { index: true, element: <AdminMessagePage /> },
              // support-tickets/:conversationId, warning-threads/:conversationId
              {
                path: ":segment/:conversationId",
                element: <AdminMessagePage />,
              },
            ],
          },
          {
            path: "payments",
            handle: { title: "Payment Management" } satisfies RouteHandle,
            element: <AdminPaymentsManagementPage />,
          },
          {
            path: "categories",
            handle: { title: "Category Management" } satisfies RouteHandle,
            element: <AdminCategoriesManagementPage />,
          },
          {
            path: "blogs",
            handle: { title: "Blogs Management" } satisfies RouteHandle,
            element: <AdminBlogManagementPage />,
          },
          {
            path: "reports",
            handle: { title: "Platform Reports" } satisfies RouteHandle,
            element: <AdminReportsManagementPage />,
          },
          {
            path: "setting",
            handle: { title: "Settings" } satisfies RouteHandle,
            element: <AdminSettingsPage />,
          },
          {
            path: "referral",
            handle: { title: "Referral Program" } satisfies RouteHandle,
            children: [
              { index: true, element: <Navigate to="overview" replace /> },
              {
                path: "overview",
                handle: { title: "Overview" } satisfies RouteHandle,
                element: <AdminReferralOverviewPage />,
              },
              {
                path: "list",
                handle: { title: "Referrals" } satisfies RouteHandle,
                element: <AdminReferralListPage />,
              },
              {
                path: "rewards",
                handle: { title: "Rewards" } satisfies RouteHandle,
                element: <AdminReferralRewardsPage />,
              },
              {
                path: "fraud-flags",
                handle: { title: "Fraud Flags" } satisfies RouteHandle,
                element: <AdminReferralFraudFlagsPage />,
              },
              {
                path: "settings",
                handle: { title: "Settings" } satisfies RouteHandle,
                element: <AdminReferralSettingsPage />,
              },
            ],
          },
        ],
      },
      {
        element: <RouteGuard allowedRoles={["seeker", "provider"]} />,
        path: "message",
        handle: { title: "Messages" } satisfies RouteHandle,
        children: [
          { index: true, element: <ChatPage /> },
          { path: ":conversationId", element: <ChatPage /> },
          // warning-threads/:conversationId, support-tickets/:conversationId
          {
            path: ":segment/:conversationId",
            element: <ChatPage />,
          },
        ],
      },
      {
        path: "notification",
        handle: { title: "My Notification" } satisfies RouteHandle,
        element: (
          <RouteGuard allowedRoles={["seeker", "provider", "admin"]}>
            <NotificationPage />
          </RouteGuard>
        ),
      },
      {
        path: "report",
        handle: { title: "Reports" } satisfies RouteHandle,
        element: (
          <RouteGuard allowedRoles={["seeker", "provider"]}>
            <ReportPage />
          </RouteGuard>
        ),
      },
    ],
  },
]);
