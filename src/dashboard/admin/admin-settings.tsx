import { NotificationsTab } from "@/components/provider-settings/notifications-tab";
import { PasswordTab } from "@/components/provider-settings/password-tab";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useTabParam } from "@/hooks/use-tab-param";

const ADMIN_SETTINGS_TAB_VALUES = ["password", "notifications"] as const;

type AdminSettingsTab = (typeof ADMIN_SETTINGS_TAB_VALUES)[number];

const ADMIN_SETTINGS_TABS: readonly { value: AdminSettingsTab; label: string }[] = [
  { value: "password", label: "Password" },
  { value: "notifications", label: "Notifications" },
];

/** Admin Settings page: Password & Security and Notification Preferences. */
export default function AdminSettingsPage() {
  const [tab, setTab] = useTabParam(ADMIN_SETTINGS_TAB_VALUES, "password");

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Settings</h1>

      <Tabs
        value={tab}
        onValueChange={(value) => setTab(value as AdminSettingsTab)}
        className="gap-6"
      >
        <TabsList className="grid h-auto w-full grid-cols-2 gap-1 rounded-xl border bg-accent/60 p-1 sm:flex sm:w-fit">
          {ADMIN_SETTINGS_TABS.map((item) => (
            <TabsTrigger
              key={item.value}
              value={item.value}
              className="h-10 rounded-lg px-5 text-sm font-medium data-[state=active]:bg-card data-[state=active]:font-semibold data-[state=active]:shadow-xs sm:text-base"
            >
              {item.label}
            </TabsTrigger>
          ))}
        </TabsList>

        <TabsContent value="password" className="w-full max-w-3xl">
          <PasswordTab singleColumn />
        </TabsContent>

        <TabsContent value="notifications" className="w-full max-w-3xl">
          <NotificationsTab singleColumn />
        </TabsContent>
      </Tabs>
    </div>
  );
}
