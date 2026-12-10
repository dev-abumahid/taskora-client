/** Types for Provider Account Settings & Verification APIs. */

export type T_location_option = {
  id: string;
  label: string;
  code?: string;
};

export type T_provider_completeness = {
  profile: string;
  professionalDetails?: string;
  workInfo?: string;
  bankDetail?: string;
  verification?: string;
  stripeAccount?: string;
};

export type T_user_profile = {
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  avatarUrl: string;
  dateOfBirth: string;
  streetAddress: string;
  suburb: string;
  state: string;
  postcode: string;
  country: string;
  hasProfile: boolean;
  /** Set once the phone number is confirmed with a one-time code. */
  phoneVerified: boolean;
};

export type T_profile_payload = {
  firstName: string;
  lastName: string;
  phone: string;
  avatarUrl?: string;
  dateOfBirth?: string;
  streetAddress: string;
  suburb: string;
  state: string;
  postcode: string;
  country: string;
};

export type T_professional_attachment = {
  url: string;
  sortOrder: number;
};

export type T_skill_link = {
  id: string;
  name?: string;
  categoryId?: string;
};

export type T_professional_details = {
  categoryIds: string[];
  skillIds: string[];
  skillLinks?: T_skill_link[];
  ratePerHourWeekday?: number;
  ratePerHourWeekend?: number;
  ratePerHourHoliday?: number;
  subscriptionRate1Month?: number;
  subscriptionRate3Months?: number;
  subscriptionRate6Months?: number;
  education: string;
  yearsOfExperience?: number;
  bio: string;
  attachments: T_professional_attachment[];
  exists: boolean;
};

export type T_professional_details_payload = Omit<
  T_professional_details,
  "exists"
>;

export type T_skill_item = {
  id: string;
  name: string;
};

export type T_work_info = {
  businessName: string;
  abn: string;
  acn: string;
  exists: boolean;
};

export type T_work_info_payload = Omit<T_work_info, "exists">;

export type T_employee = {
  id: string;
  name: string;
  designation: string;
  avatarUrl?: string;
};

export type T_employee_payload = {
  name: string;
  designation: string;
  avatarUrl?: string;
};

export type T_certification = {
  id: string;
  name: string;
  licenseNumber: string;
  licenseType: string;
  state: string;
  postcode: string;
};

export type T_certification_payload = Omit<T_certification, "id">;

export type T_bank_details = {
  bankName: string;
  accountNumber: string;
  bsbNumber: string;
  accountHolderName: string;
  exists: boolean;
};

export type T_bank_details_payload = Omit<T_bank_details, "exists">;

export type T_stripe_status = {
  state: string;
  onboarded: boolean;
  payoutsEnabled: boolean;
  chargesEnabled: boolean;
  email?: string;
  onboardingCompletedAt?: string;
  disabledReason?: string;
  requirementsDue: string[];
};

export type T_notification_settings = {
  emailEnabled: boolean;
  pushEnabled: boolean;
  messageAlertsEnabled: boolean;
};

export type T_verification_step_file = {
  fileUrl?: string;
  label?: string;
  frontUrl?: string;
  backUrl?: string;
  passportFileUrl?: string;
  vevoFileUrl?: string;
};

export type T_verification_step = {
  id?: string;
  stepType: string;
  status: string;
  isSubmitted: boolean;
  abn?: string;
  identityType?: string;
  rightToWorkStatus?: string;
  citizenDocumentType?: string;
  policeRefNo?: string;
  rejectionReason?: string;
  rejectionNote?: string;
  file?: T_verification_step_file;
};

export type T_verification_case = {
  id?: string;
  status: string;
  steps: T_verification_step[];
};
