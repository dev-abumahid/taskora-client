import type { ApiResponse } from "@/types/global.types";
import type { T_support_ticket_request } from "@/types/support";
import { baseApi } from "../baseApi";

const supportApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Requires a logged-in user. */
    createSupportTicket: builder.mutation<
      ApiResponse<unknown>,
      T_support_ticket_request
    >({
      query: (body) => ({
        url: "/support-tickets",
        method: "POST",
        body,
      }),
      invalidatesTags: ["SUPPORT_TICKET"],
    }),
  }),
});

export const { useCreateSupportTicketMutation } = supportApi;
