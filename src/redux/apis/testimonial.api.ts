import type { ApiResponse } from "@/types/global.types";
import type { T_testimonial } from "@/types/testimonial";
import { baseApi } from "../baseApi";

const testimonialApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getTestimonials: builder.query<ApiResponse<T_testimonial[]>, void>({
      query: () => ({
        url: "/reviews/testimonials",
        method: "GET",
      }),
      providesTags: ["REVIEW"],
    }),
  }),
});

export const { useGetTestimonialsQuery } = testimonialApi;
