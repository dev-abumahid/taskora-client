import { DeleteAccountSection } from "./delete-account-section";
import { EmployeesSection } from "./employees-section";
import { ProfessionalDetailsSection } from "./professional-details-section";
import { ProfileInfoSection } from "./profile-info-section";
import { WorkInfoSection } from "./work-info-section";

/** Two-column Profile tab combining personal, professional, team, work info, and account deletion. */
export function ProfileTab({
  isProfileComplete,
}: {
  isProfileComplete: boolean;
}) {
  return (
    <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
      <div className="flex flex-col gap-6">
        <ProfileInfoSection />
        <WorkInfoSection isProfileComplete={isProfileComplete} />
        <DeleteAccountSection />
      </div>
      <div className="flex flex-col gap-6">
        <ProfessionalDetailsSection isProfileComplete={isProfileComplete} />
        <EmployeesSection isProfileComplete={isProfileComplete} />
      </div>
    </div>
  );
}
