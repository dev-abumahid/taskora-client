export type T_user_role = "seeker" | "provider" | "admin";

export type T_login_request = {
  email: string;
  password: string;
};

/** User object returned by Supabase Auth. Role and name live in user_metadata. */
export type T_supabase_user = {
  id: string;
  email?: string;
  /** Empty for a sign-up with an email that is already registered. */
  identities?: unknown[];
  user_metadata?: {
    role?: string;
    first_name?: string;
    last_name?: string;
    full_name?: string;
    given_name?: string;
    family_name?: string;
    name?: string;
    pending_redirect_to?: string;
    avatar_url?: string;
    picture?: string;
    referral_code?: string;
    referral_source?: string;
  };
};

/** Session returned by Supabase Auth (password, refresh and OAuth sign-in). */
export type T_supabase_session = {
  access_token: string;
  refresh_token: string;
  expires_in: number;
  /** Unix time (seconds) when the access token expires. */
  expires_at?: number;
  token_type: string;
  user: T_supabase_user;
};

/** Body for POST /users/sync (creates the backend user on first login). */
export type T_user_sync_request = {
  referralCode?: string;
  referralSource?: string;
};

/** Extra data saved on the Supabase user at sign-up. */
export type T_signup_metadata = {
  first_name: string;
  last_name: string;
  full_name: string;
  role: T_user_role;
  referral_code?: string;
  referral_source?: string;
  pending_redirect_to?: string;
};

export type T_signup_request = {
  email: string;
  password: string;
  data: T_signup_metadata;
  /** Where the email confirmation link sends the user back to. */
  redirectTo: string;
};

/** Sign-up returns a session, or just the user when email confirmation is on. */
export type T_signup_response = T_supabase_session | T_supabase_user;

/** GET /referrals/validate/:code */
export type T_referral_validation = {
  valid: boolean;
  program: "seeker" | "provider" | null;
};

/** Body for POST /me/profile. */
export type T_profile_update_request = {
  firstName: string;
  lastName: string;
  avatarUrl?: string;
};

export type T_forgot_password_request = {
  email: string;
  /** Where the reset email link sends the user back to. */
  redirectTo: string;
};

/** Body for Supabase Auth POST /verify (email link with a token hash). */
export type T_verify_otp_request = {
  token_hash: string;
  type: "recovery" | "signup" | "magiclink";
};
