export interface ApiResponse<T = unknown> {
  success: boolean;
  message: string;
  data: T;
  meta?: unknown;
}

export interface ApiErrorResponse {
  success: false;
  message: string;
  errorSources?: { path: string; message: string }[];
}
