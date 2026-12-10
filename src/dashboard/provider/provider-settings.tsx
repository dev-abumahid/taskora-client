import { BankAccountTab } from "@/components/provider-settings/bank-account-tab";
import { CertificationTab } from "@/components/provider-settings/certification-tab";
import { NotificationsTab } from "@/components/provider-settings/notifications-tab";
import { PasswordTab } from "@/components/provider-settings/password-tab";
import { ProfileTab } from "@/components/provider-settings/profile-tab";
import { ProtectedTabGuard } from "@/components/provider-settings/settings-card";
import { VerificationTab } from "@/components/provider-settings/verification-tab";
import { RequireAuth } from "@/components/shared/require-auth";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useGetProviderCompletenessQuery } from "@/redux/apis/provider-settings.api";
import { useSearchParams } from "react-router";

const SETTINGS_TABS = [
  { value: "profile", label: "Profile" },
  { value: "verification", label: "Verification" },
  { value: "certification", label: "Certification" },
  { value: "password", label: "Password" },
  { value: "bank-account", label: "Bank Account" },
  { value: "notifications", label: "Notifications" },
] as const;

type SettingsTabValue = (typeof SETTINGS_TABS)[number]["value"];

function isSettingsTab(value: string | null): value is SettingsTabValue {
  return SETTINGS_TABS.some((item) => item.value === value);
}

function ProviderSettingsContent() {
  const [params, setParams] = useSearchParams();
  const tabParam = params.get("tab");
  const activeTab: SettingsTabValue = isSettingsTab(tabParam)
    ? tabParam
    : "profile";

  const setTab = (next: string) =>
    setParams(next === "profile" ? {} : { tab: next }, { replace: true });

  const { data: completeness, isLoading: loadingCompleteness } =
    useGetProviderCompletenessQuery();

  const isProfileComplete = loadingCompleteness
    ? true
    : completeness?.profile === "completed";

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Account Settings</h1>

      <Tabs value={activeTab} onValueChange={setTab} className="gap-6">
        <TabsList className="flex h-auto w-full flex-wrap justify-start gap-1 rounded-xl border bg-card p-1">
          {SETTINGS_TABS.map((item) => (
            <TabsTrigger
              key={item.value}
              value={item.value}
              className="h-10 rounded-lg px-4 text-sm font-medium data-[state=active]:bg-accent data-[state=active]:font-semibold data-[state=active]:shadow-none sm:text-base dark:data-[state=active]:bg-accent"
            >
              {item.label}
            </TabsTrigger>
          ))}
        </TabsList>

        <TabsContent value="profile">
          <ProfileTab isProfileComplete={completeness?.profile === "completed"} />
        </TabsContent>

        <TabsContent value="verification">
          <ProtectedTabGuard
            isLocked={!isProfileComplete}
            onGoToProfile={() => setTab("profile")}
          >
            <VerificationTab />
          </ProtectedTabGuard>
        </TabsContent>

        <TabsContent value="certification">
          <ProtectedTabGuard
            isLocked={!isProfileComplete}
            onGoToProfile={() => setTab("profile")}
          >
            <CertificationTab />
          </ProtectedTabGuard>
        </TabsContent>

        <TabsContent value="password">
          <PasswordTab />
        </TabsContent>

        <TabsContent value="bank-account">
          <ProtectedTabGuard
            isLocked={!isProfileComplete}
            onGoToProfile={() => setTab("profile")}
          >
            <BankAccountTab />
          </ProtectedTabGuard>
        </TabsContent>

        <TabsContent value="notifications">
          <NotificationsTab />
        </TabsContent>
      </Tabs>
    </div>
  );
}

/** Provider Account Settings page, ported from old_flutter account_setting_provider_page.dart with 2-column tabs. */
export default function ProviderSettingsPage() {
  return (
    <RequireAuth>
      <ProviderSettingsContent />
    </RequireAuth>
  );
}
