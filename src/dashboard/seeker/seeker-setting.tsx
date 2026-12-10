import { DeleteAccountSection } from "@/components/provider-settings/delete-account-section";
import { NotificationsTab } from "@/components/provider-settings/notifications-tab";
import { PasswordTab } from "@/components/provider-settings/password-tab";
import { ProfileInfoSection } from "@/components/provider-settings/profile-info-section";
import { ProtectedTabGuard } from "@/components/provider-settings/settings-card";
import { CardsTab } from "@/components/seeker-settings/cards-tab";
import {
  SEEKER_SETTINGS_TAB_VALUES,
  SEEKER_SETTINGS_TABS,
} from "@/components/seeker-settings/settings-tabs";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useTabParam } from "@/hooks/use-tab-param";
import { useGetProviderCompletenessQuery } from "@/redux/apis/provider-settings.api";

/** Tabs and their content share one centred column (700px in Flutter). */
const COLUMN = "mx-auto w-full max-w-2xl";

/** Seeker Account Settings: Profile, Password, Cards and Notifications. */
export default function SeekerSettingPage() {
  const [tab, setTab] = useTabParam(SEEKER_SETTINGS_TAB_VALUES, "profile");
  const { data: completeness, isLoading } = useGetProviderCompletenessQuery();
  // Cards unlock once the profile is complete (assume so while loading).
  const isProfileComplete = isLoading || completeness?.profile === "completed";

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className={`${COLUMN} text-2xl font-bold text-foreground`}>
        Account Settings
      </h1>

      <Tabs
        value={tab}
        onValueChange={(value) => setTab(value as typeof tab)}
        className="gap-6"
      >
        <TabsList
          className={`${COLUMN} grid h-auto grid-cols-2 gap-1 rounded-xl border bg-card p-1 sm:grid-cols-4`}
        >
          {SEEKER_SETTINGS_TABS.map((item) => (
            <TabsTrigger
              key={item.value}
              value={item.value}
              className="h-10 rounded-lg px-4 text-sm font-medium data-[state=active]:bg-accent data-[state=active]:font-semibold data-[state=active]:shadow-none sm:text-base dark:data-[state=active]:bg-accent"
            >
              {item.label}
            </TabsTrigger>
          ))}
        </TabsList>

        <TabsContent value="profile" className={COLUMN}>
          <div className="flex flex-col gap-6">
            <ProfileInfoSection />
            <DeleteAccountSection />
          </div>
        </TabsContent>

        <TabsContent value="password" className={COLUMN}>
          <PasswordTab singleColumn />
        </TabsContent>

        <TabsContent value="cards" className={COLUMN}>
          <ProtectedTabGuard
            isLocked={!isProfileComplete}
            onGoToProfile={() => setTab("profile")}
          >
            <CardsTab />
          </ProtectedTabGuard>
        </TabsContent>

        <TabsContent value="notifications" className={COLUMN}>
          <NotificationsTab singleColumn />
        </TabsContent>
      </Tabs>
    </div>
  );
}
