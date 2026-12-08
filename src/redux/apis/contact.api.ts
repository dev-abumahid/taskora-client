import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";

export type T_contact_request = {
  name: string;
  email: string;
  message: string;
};

const contactApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    sendContactMessage: builder.mutation<
      ApiResponse<unknown>,
      T_contact_request
    >({
      query: (body) => ({
        url: "/contact",
        method: "POST",
        body,
      }),
    }),
  }),
});

export const { useSendContactMessageMutation } = contactApi;
