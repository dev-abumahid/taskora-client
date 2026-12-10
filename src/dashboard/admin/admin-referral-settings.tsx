import { PROGRAMS } from "@/components/admin-referral/referral-options";
import { ProgramSettingsPanel } from "@/components/admin-referral/program-settings-panel";
import { StatusNotice } from "@/components/shared/status-notice";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useTabParam } from "@/hooks/use-tab-param";
import type { T_referral_program } from "@/types/admin-referral";
import { useState } from "react";

const TABS: { value: T_referral_program; label: string }[] = [
  { value: "seeker", label: "Seeker Program" },
  { value: "provider", label: "Provider Program" },
];

/** Rules, reward amounts and fraud limits of both referral programs. */
export default function AdminReferralSettingsPage() {
  const [program, setProgram] = useTabParam(PROGRAMS, "seeker");
  const [notice, setNotice] = useState<string | null>(null);

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">
          Referral Program Settings
        </h1>
        <p className="max-w-3xl text-sm text-muted-foreground">
          Configure referral rules, dual reward amounts, milestone
          qualifications, and anti-fraud velocity limits for both Seeker and
          Provider programs.
        </p>
      </div>

      <StatusNotice message={notice} onDismiss={() => setNotice(null)} />

      <Tabs
        value={program}
        onValueChange={(next) => {
          setNotice(null);
          setProgram(next as T_referral_program);
        }}
        className="gap-6"
      >
        <TabsList className="grid h-auto w-full grid-cols-2 rounded-xl bg-accent p-1 sm:flex sm:w-fit">
          {TABS.map((tab) => (
            <TabsTrigger
              key={tab.value}
              value={tab.value}
              className="h-9 rounded-lg px-5 text-sm font-medium data-[state=active]:font-semibold"
            >
              {tab.label}
            </TabsTrigger>
          ))}
        </TabsList>
        {TABS.map((tab) => (
          <TabsContent key={tab.value} value={tab.value}>
            <ProgramSettingsPanel program={tab.value} onNotice={setNotice} />
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
