/** GET /reviews/testimonials item (ReviewResponseDto.fromTestimonial on the server). */
export type T_testimonial = {
  seekerName: string;
  seekerAvatarUrl?: string | null;
  rating: number;
  comment?: string | null;
  createdAt: string; // ISO 8601 timestamp
};
