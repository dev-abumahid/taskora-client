import type {
  T_bank_details,
  T_bank_details_payload,
  T_certification,
  T_certification_payload,
  T_employee,
  T_employee_payload,
  T_location_option,
  T_notification_settings,
  T_professional_details,
  T_professional_details_payload,
  T_profile_payload,
  T_provider_completeness,
  T_skill_item,
  T_stripe_status,
  T_user_profile,
  T_verification_case,
  T_verification_step,
  T_verification_step_file,
  T_work_info,
  T_work_info_payload,
} from "@/types/provider-settings";
import type { FetchBaseQueryError } from "@reduxjs/toolkit/query";
import { baseApi } from "../baseApi";
import { supabaseAuthQuery } from "../supabaseAuthQuery";

type Json = Record<string, unknown>;

const obj = (v: unknown): Json =>
  v && typeof v === "object" && !Array.isArray(v) ? (v as Json) : {};
const str = (v: unknown) =>
  typeof v === "string" || typeof v === "number" ? String(v) : "";
const num = (v: unknown): number | undefined => {
  if (v === null || v === undefined || v === "") return undefined;
  const n = Number(v);
  return Number.isNaN(n) ? undefined : n;
};

function unwrap<T = Json>(response: unknown): T {
  const body = obj(response);
  if (body.data !== undefined) return body.data as T;
  return response as T;
}

function toVerificationFile(raw: Json): T_verification_step_file {
  const fileUrl = str(raw.fileUrl) || undefined;
  const label = str(raw.label).toLowerCase() || undefined;
  return {
    fileUrl,
    label: str(raw.label) || undefined,
    frontUrl: str(raw.frontUrl) || (label === "front" ? fileUrl : undefined),
    backUrl: str(raw.backUrl) || (label === "back" ? fileUrl : undefined),
    passportFileUrl:
      str(raw.passportFileUrl) || (label === "passport" ? fileUrl : undefined),
    vevoFileUrl:
      str(raw.vevoFileUrl) || (label === "vevo" ? fileUrl : undefined),
  };
}

function toVerificationStep(raw: Json): T_verification_step {
  const files = Array.isArray(raw.files)
    ? (raw.files as Json[]).map(toVerificationFile)
    : [];
  let file =
    raw.file && typeof raw.file === "object"
      ? toVerificationFile(obj(raw.file))
      : undefined;
  if (!file && files.length > 0) {
    file = {
      fileUrl: files.find((f) => f.fileUrl)?.fileUrl,
      frontUrl: files.find((f) => f.frontUrl)?.frontUrl,
      backUrl: files.find((f) => f.backUrl)?.backUrl,
      passportFileUrl: files.find((f) => f.passportFileUrl)?.passportFileUrl,
      vevoFileUrl: files.find((f) => f.vevoFileUrl)?.vevoFileUrl,
    };
  }
  const status = str(raw.status) || "pending";
  return {
    id: str(raw.id) || undefined,
    stepType: str(raw.stepType),
    status,
    isSubmitted:
      raw.isSubmitted === true ||
      status === "submitted" ||
      status === "approved" ||
      files.length > 0 ||
      Boolean(file?.fileUrl),
    abn: str(raw.abn) || undefined,
    identityType: str(raw.identityType) || undefined,
    rightToWorkStatus: str(raw.rightToWorkStatus) || undefined,
    citizenDocumentType: str(raw.citizenDocumentType) || undefined,
    policeRefNo: str(raw.policeRefNo) || undefined,
    rejectionReason: str(raw.rejectionReason) || undefined,
    rejectionNote: str(raw.rejectionNote) || undefined,
    file,
  };
}

const providerSettingsApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getProviderCompleteness: builder.query<T_provider_completeness, void>({
      query: () => ({ url: "/me/profile-completeness", method: "GET" }),
      transformResponse: (res: unknown) => {
        const data = obj(unwrap(res));
        return {
          profile: str(data.profile) || "incomplete",
          professionalDetails: str(data.professionalDetails) || undefined,
          workInfo: str(data.workInfo) || undefined,
          bankDetail: str(data.bankDetail) || undefined,
          verification: str(data.verification) || undefined,
          stripeAccount: str(data.stripeAccount) || undefined,
        };
      },
      providesTags: ["ME"],
    }),

    getMyProfile: builder.query<T_user_profile, void>({
      queryFn: async (_arg, _api, _extraOptions, baseQuery) => {
        const res = await baseQuery({ url: "/me", method: "GET" });
        if (res.error) {
          if (res.error.status === 404) {
            return {
              data: {
                firstName: "",
                lastName: "",
                email: "",
                phone: "",
                avatarUrl: "",
                dateOfBirth: "",
                streetAddress: "",
                suburb: "",
                state: "",
                postcode: "",
                country: "AU",
                hasProfile: false,
                phoneVerified: false,
              },
            };
          }
          return { error: res.error };
        }
        const data = obj(unwrap(res.data));
        const profile = obj(data.profile ?? data);
        const phone = str(profile.phone ?? data.phone);
        return {
          data: {
            firstName: str(profile.firstName ?? data.firstName),
            lastName: str(profile.lastName ?? data.lastName),
            email: str(profile.email ?? data.email),
            phone,
            avatarUrl: str(profile.avatarUrl ?? data.avatarUrl),
            dateOfBirth: str(profile.dateOfBirth ?? data.dateOfBirth),
            streetAddress: str(profile.streetAddress ?? data.streetAddress),
            suburb: str(profile.suburb ?? data.suburb),
            state: str(profile.state ?? data.state),
            postcode: str(profile.postcode ?? data.postcode),
            country: str(profile.country ?? data.country) || "AU",
            hasProfile: Boolean(phone || profile.streetAddress),
            phoneVerified:
              (profile.phoneVerified ?? data.phoneVerified) === true,
          },
        };
      },
      providesTags: ["ME"],
    }),

    saveMyProfile: builder.mutation<
      string,
      { payload: T_profile_payload; isEdit: boolean }
    >({
      queryFn: async ({ payload, isEdit }, _api, _extra, baseQuery) => {
        if (isEdit) {
          const res = await baseQuery({
            url: "/me/profile",
            method: "PATCH",
            body: payload,
          });
          if (res.error) return { error: res.error };
          return {
            data: str(obj(res.data).message) || "Profile updated successfully.",
          };
        }
        const createRes = await baseQuery({
          url: "/me/profile",
          method: "POST",
          body: payload,
        });
        if (createRes.error && createRes.error.status === 409) {
          const patchRes = await baseQuery({
            url: "/me/profile",
            method: "PATCH",
            body: payload,
          });
          if (patchRes.error) return { error: patchRes.error };
          return {
            data:
              str(obj(patchRes.data).message) ||
              "Profile updated successfully.",
          };
        }
        if (createRes.error) return { error: createRes.error };
        return {
          data:
            str(obj(createRes.data).message) || "Profile saved successfully.",
        };
      },
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    /** Texts a one-time code to the profile's phone; resolves to the API's message. */
    sendPhoneOtp: builder.mutation<string, void>({
      query: () => ({ url: "/me/phone/send-otp", method: "POST" }),
      transformResponse: (res: unknown) =>
        str(obj(unwrap(res)).message) ||
        str(obj(res).message) ||
        "Verification code sent.",
    }),

    /** Confirms the phone with the 6-digit code. */
    verifyPhoneOtp: builder.mutation<string, string>({
      query: (code) => ({
        url: "/me/phone/verify-otp",
        method: "POST",
        body: { code },
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Phone number verified.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    deleteMyAccount: builder.mutation<void, void>({
      query: () => ({ url: "/me", method: "DELETE" }),
    }),

    getLocationStates: builder.query<
      T_location_option[],
      { search?: string; page?: number; limit?: number }
    >({
      query: ({ search, page = 1, limit = 50 }) => ({
        url: "/locations/states",
        method: "GET",
        params: { page, limit, ...(search ? { search } : {}) },
      }),
      transformResponse: (res: unknown) => {
        const data = obj(unwrap(res));
        const items = Array.isArray(data.items)
          ? (data.items as Json[])
          : Array.isArray(data)
            ? (data as Json[])
            : [];
        return items.map((item) => ({
          id: str(item.id ?? item.code ?? item.label ?? item.name),
          label: str(item.label ?? item.name ?? item.code),
          code: str(item.code) || undefined,
        }));
      },
    }),

    getLocationSuburbs: builder.query<
      T_location_option[],
      { state?: string; search?: string; page?: number; limit?: number }
    >({
      query: ({ state, search, page = 1, limit = 50 }) => ({
        url: "/locations/suburbs",
        method: "GET",
        params: {
          page,
          limit,
          ...(state ? { state } : {}),
          ...(search ? { search } : {}),
        },
      }),
      transformResponse: (res: unknown) => {
        const data = obj(unwrap(res));
        const items = Array.isArray(data.items)
          ? (data.items as Json[])
          : Array.isArray(data)
            ? (data as Json[])
            : [];
        return items.map((item) => ({
          id: str(item.id ?? item.label ?? item.name),
          label: str(item.label ?? item.name),
        }));
      },
    }),

    getCategorySkills: builder.query<T_skill_item[], string>({
      query: (categoryId) => ({
        url: `/categories/all-skills/${encodeURIComponent(categoryId)}`,
        method: "GET",
      }),
      transformResponse: (res: unknown) => {
        const raw = unwrap(res);
        const items = Array.isArray(raw)
          ? (raw as Json[])
          : Array.isArray(obj(raw).items)
            ? (obj(raw).items as Json[])
            : Array.isArray(obj(raw).skills)
              ? (obj(raw).skills as Json[])
              : [];
        return items.map((item) => ({
          id: str(item.id ?? item._id),
          name: str(item.name ?? item.title),
        }));
      },
    }),

    getProfessionalDetails: builder.query<T_professional_details, void>({
      queryFn: async (_arg, _api, _extra, baseQuery) => {
        const res = await baseQuery({
          url: "/me/professional-details",
          method: "GET",
        });
        if (res.error) {
          if (res.error.status === 404) {
            return {
              data: {
                categoryIds: [],
                skillIds: [],
                education: "",
                bio: "",
                attachments: [],
                exists: false,
              },
            };
          }
          return { error: res.error };
        }
        const data = obj(unwrap(res.data));
        const categoryIds = Array.isArray(data.categoryIds)
          ? data.categoryIds.map(str).filter(Boolean)
          : Array.isArray(data.categories)
            ? (data.categories as Json[])
                .map((c) => str(obj(c).id ?? c))
                .filter(Boolean)
            : [];
        const skillIds = Array.isArray(data.skillIds)
          ? data.skillIds.map(str).filter(Boolean)
          : Array.isArray(data.skills)
            ? (data.skills as Json[])
                .map((s) => str(obj(s).id ?? s))
                .filter(Boolean)
            : [];
        const skillLinks = Array.isArray(data.skills)
          ? (data.skills as Json[])
              .map((s) => {
                const item = obj(s);
                const id = str(item.id ?? item._id ?? s);
                return id
                  ? {
                      id,
                      name: str(item.name) || undefined,
                      categoryId: str(item.categoryId) || undefined,
                    }
                  : null;
              })
              .filter((x): x is NonNullable<typeof x> => x !== null)
          : [];
        const attachments = Array.isArray(data.attachments)
          ? (data.attachments as Json[])
              .map((a, idx) => ({
                url: str(obj(a).url ?? a),
                sortOrder: num(obj(a).sortOrder) ?? idx,
              }))
              .filter((a) => Boolean(a.url))
          : [];

        return {
          data: {
            categoryIds,
            skillIds,
            skillLinks,
            ratePerHourWeekday: num(data.ratePerHourWeekday),
            ratePerHourWeekend: num(data.ratePerHourWeekend),
            ratePerHourHoliday: num(data.ratePerHourHoliday),
            subscriptionRate1Month: num(data.subscriptionRate1Month),
            subscriptionRate3Months: num(data.subscriptionRate3Months),
            subscriptionRate6Months: num(data.subscriptionRate6Months),
            education: str(data.education),
            yearsOfExperience: num(data.yearsOfExperience),
            bio: str(data.bio),
            attachments,
            exists: true,
          },
        };
      },
      providesTags: ["ME"],
    }),

    saveProfessionalDetails: builder.mutation<
      string,
      { payload: T_professional_details_payload; isEdit: boolean }
    >({
      query: ({ payload, isEdit }) => ({
        url: "/me/professional-details",
        method: isEdit ? "PATCH" : "POST",
        body: payload,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Professional details saved successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getWorkInfo: builder.query<T_work_info, void>({
      queryFn: async (_arg, _api, _extra, baseQuery) => {
        const res = await baseQuery({ url: "/me/work-info", method: "GET" });
        if (res.error) {
          if (res.error.status === 404) {
            return {
              data: { businessName: "", abn: "", acn: "", exists: false },
            };
          }
          return { error: res.error };
        }
        const data = obj(unwrap(res.data));
        return {
          data: {
            businessName: str(data.businessName),
            abn: str(data.abn),
            acn: str(data.acn),
            exists: Boolean(data.businessName || data.abn || data.acn),
          },
        };
      },
      providesTags: ["ME"],
    }),

    saveWorkInfo: builder.mutation<
      string,
      { payload: T_work_info_payload; isEdit: boolean }
    >({
      query: ({ payload, isEdit }) => ({
        url: "/me/work-info",
        method: isEdit ? "PATCH" : "POST",
        body: payload,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Work info saved successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getEmployees: builder.query<T_employee[], void>({
      queryFn: async (_arg, _api, _extra, baseQuery) => {
        const res = await baseQuery({ url: "/me/employees", method: "GET" });
        if (res.error) {
          if (res.error.status === 404) return { data: [] };
          return { error: res.error };
        }
        const raw = unwrap(res.data);
        const list = Array.isArray(raw) ? (raw as Json[]) : [];
        return {
          data: list.map((item) => ({
            id: str(item.id ?? item._id),
            name: str(item.name),
            designation: str(item.designation),
            avatarUrl: str(item.avatarUrl) || undefined,
          })),
        };
      },
      providesTags: ["ME"],
    }),

    createEmployee: builder.mutation<string, T_employee_payload>({
      query: (body) => ({ url: "/me/employees", method: "POST", body }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Employee added successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    updateEmployee: builder.mutation<
      string,
      { id: string; body: T_employee_payload }
    >({
      query: ({ id, body }) => ({
        url: `/me/employees/${encodeURIComponent(id)}`,
        method: "PATCH",
        body,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Employee updated successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    deleteEmployee: builder.mutation<string, string>({
      query: (id) => ({
        url: `/me/employees/${encodeURIComponent(id)}`,
        method: "DELETE",
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Employee removed.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getCertifications: builder.query<T_certification[], void>({
      query: () => ({ url: "/me/certifications", method: "GET" }),
      transformResponse: (res: unknown) => {
        const raw = unwrap(res);
        const list = Array.isArray(raw) ? (raw as Json[]) : [];
        return list.map((item) => ({
          id: str(item.id ?? item._id),
          name: str(item.name),
          licenseNumber: str(item.licenseNumber),
          licenseType: str(item.licenseType),
          state: str(item.state),
          postcode: str(item.postcode),
        }));
      },
      providesTags: ["ME"],
    }),

    createCertification: builder.mutation<string, T_certification_payload>({
      query: (body) => ({ url: "/me/certifications", method: "POST", body }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Certification saved successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    updateCertification: builder.mutation<
      string,
      { id: string; body: Partial<T_certification_payload> }
    >({
      query: ({ id, body }) => ({
        url: `/me/certifications/${encodeURIComponent(id)}`,
        method: "PATCH",
        body,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Certification updated successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getBankDetails: builder.query<T_bank_details, void>({
      queryFn: async (_arg, _api, _extra, baseQuery) => {
        const res = await baseQuery({ url: "/me/bank-details", method: "GET" });
        if (res.error) {
          if (res.error.status === 404) {
            return {
              data: {
                bankName: "",
                accountNumber: "",
                bsbNumber: "",
                accountHolderName: "",
                exists: false,
              },
            };
          }
          return { error: res.error };
        }
        const data = obj(unwrap(res.data));
        const bankName = str(data.bankName);
        return {
          data: {
            bankName,
            accountNumber: str(data.accountNumber),
            bsbNumber: str(data.bsbNumber),
            accountHolderName: str(data.accountHolderName),
            exists: Boolean(bankName || data.accountNumber),
          },
        };
      },
      providesTags: ["ME"],
    }),

    saveBankDetails: builder.mutation<
      string,
      { payload: T_bank_details_payload; isEdit: boolean }
    >({
      query: ({ payload, isEdit }) => ({
        url: "/me/bank-details",
        method: isEdit ? "PATCH" : "POST",
        body: payload,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Bank details saved successfully.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getStripeStatus: builder.query<T_stripe_status, void>({
      query: () => ({ url: "/me/stripe/status", method: "GET" }),
      transformResponse: (res: unknown) => {
        const data = obj(unwrap(res));
        return {
          state: str(data.state) || "not_started",
          onboarded: data.onboarded === true,
          payoutsEnabled: data.payoutsEnabled === true,
          chargesEnabled: data.chargesEnabled === true,
          email: str(data.email) || undefined,
          onboardingCompletedAt: str(data.onboardingCompletedAt) || undefined,
          disabledReason: str(data.disabledReason) || undefined,
          requirementsDue: Array.isArray(data.requirementsDue)
            ? data.requirementsDue.map(str).filter(Boolean)
            : [],
        };
      },
      providesTags: ["ME"],
    }),

    postStripeOnboard: builder.mutation<
      { message: string; url?: string },
      void
    >({
      query: () => ({ url: "/me/stripe/onboard", method: "POST" }),
      transformResponse: (res: unknown) => {
        const root = obj(res);
        const data = obj(root.data);
        return {
          message:
            str(root.message) || "Stripe onboarding initiated successfully.",
          url: str(data.url ?? root.url) || undefined,
        };
      },
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getNotificationSettings: builder.query<T_notification_settings, void>({
      query: () => ({ url: "/users/me/notification-settings", method: "GET" }),
      transformResponse: (res: unknown) => {
        const data = obj(unwrap(res));
        return {
          emailEnabled: data.emailEnabled === true,
          pushEnabled: data.pushEnabled === true,
          messageAlertsEnabled: data.messageAlertsEnabled === true,
        };
      },
      providesTags: ["ME"],
    }),

    updateNotificationSettings: builder.mutation<
      string,
      Partial<T_notification_settings>
    >({
      query: (body) => ({
        url: "/users/me/notification-settings",
        method: "PATCH",
        body,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Notification preferences updated.",
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    getVerificationCase: builder.query<T_verification_case | null, void>({
      queryFn: async (_arg, _api, _extra, baseQuery) => {
        const res = await baseQuery({
          url: "/verification-docs/case",
          method: "GET",
        });
        if (res.error) {
          if (res.error.status === 404) return { data: null };
          return { error: res.error };
        }
        const data = obj(unwrap(res.data));
        const steps = Array.isArray(data.steps)
          ? (data.steps as Json[]).map(toVerificationStep)
          : [];
        return {
          data: {
            id: str(data.id) || undefined,
            status: str(data.status) || "pending",
            steps,
          },
        };
      },
      providesTags: ["ME"],
    }),

    submitVerificationBusiness: builder.mutation<
      unknown,
      { abn: string; fileUrl?: string }
    >({
      query: (body) => ({
        url: "/verification-docs/case/steps/business",
        method: "POST",
        body,
      }),
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    submitVerificationIdentity: builder.mutation<
      unknown,
      { identityType: string; frontUrl?: string; backUrl?: string }
    >({
      query: (body) => ({
        url: "/verification-docs/case/steps/identity",
        method: "POST",
        body,
      }),
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    createSelfieSession: builder.mutation<{ sessionUrl: string }, void>({
      query: () => ({
        url: "/verification-docs/case/steps/selfie",
        method: "POST",
      }),
      transformResponse: (res: unknown) => ({
        sessionUrl: str(obj(unwrap(res)).url),
      }),
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    submitVerificationRightToWork: builder.mutation<
      unknown,
      {
        rightToWorkStatus: string;
        citizenDocumentType?: string;
        fileUrl?: string;
        passportFileUrl?: string;
        vevoFileUrl?: string;
      }
    >({
      query: (body) => ({
        url: "/verification-docs/case/steps/right-to-work",
        method: "POST",
        body,
      }),
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    submitVerificationPoliceCheck: builder.mutation<
      unknown,
      { policeRefNo: string; fileUrl?: string }
    >({
      query: (body) => ({
        url: "/verification-docs/case/steps/police-check",
        method: "POST",
        body,
      }),
      invalidatesTags: (_res, err) => (err ? [] : ["ME"]),
    }),

    changePassword: builder.mutation<
      void,
      { email: string; currentPassword?: string; newPassword: string }
    >({
      queryFn: async (
        { email, currentPassword, newPassword },
        api,
        extraOptions,
      ) => {
        if (currentPassword) {
          const verify = await supabaseAuthQuery(
            {
              url: "/token?grant_type=password",
              method: "POST",
              body: { email, password: currentPassword },
            },
            api,
            extraOptions,
          );
          if (verify.error) {
            return {
              error: {
                status: 400,
                data: { message: "Current password is not valid." },
              } as FetchBaseQueryError,
            };
          }
        }
        const { accessToken } = (
          api.getState() as {
            auth: { accessToken: string };
          }
        ).auth;
        const update = await supabaseAuthQuery(
          {
            url: "/user",
            method: "PUT",
            headers: { Authorization: `Bearer ${accessToken}` },
            body: { password: newPassword },
          },
          api,
          extraOptions,
        );
        if (update.error) {
          return { error: update.error as FetchBaseQueryError };
        }
        return { data: undefined };
      },
    }),
  }),
});

export const {
  useGetProviderCompletenessQuery,
  useGetMyProfileQuery,
  useSaveMyProfileMutation,
  useDeleteMyAccountMutation,
  useSendPhoneOtpMutation,
  useVerifyPhoneOtpMutation,
  useGetLocationStatesQuery,
  useGetLocationSuburbsQuery,
  useGetCategorySkillsQuery,
  useGetProfessionalDetailsQuery,
  useSaveProfessionalDetailsMutation,
  useGetWorkInfoQuery,
  useSaveWorkInfoMutation,
  useGetEmployeesQuery,
  useCreateEmployeeMutation,
  useUpdateEmployeeMutation,
  useDeleteEmployeeMutation,
  useGetCertificationsQuery,
  useCreateCertificationMutation,
  useUpdateCertificationMutation,
  useGetBankDetailsQuery,
  useSaveBankDetailsMutation,
  useGetStripeStatusQuery,
  usePostStripeOnboardMutation,
  useGetNotificationSettingsQuery,
  useUpdateNotificationSettingsMutation,
  useGetVerificationCaseQuery,
  useSubmitVerificationBusinessMutation,
  useSubmitVerificationIdentityMutation,
  useCreateSelfieSessionMutation,
  useSubmitVerificationRightToWorkMutation,
  useSubmitVerificationPoliceCheckMutation,
  useChangePasswordMutation,
} = providerSettingsApi;
