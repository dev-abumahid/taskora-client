import { createSlice, type PayloadAction } from "@reduxjs/toolkit";
import type { T_supabase_session } from "@/types/auth";

export type NavigationMode = "user" | "channel";

export type TInitialState = {
  id: string;
  email: string;
  role: string;
  provider: string;
  name: string;
  photoUrl: string;
  /** Supabase session; sent to the API as a Bearer token. */
  accessToken: string;
  refreshToken: string;
  /** Unix time (seconds) when the access token expires. */
  expiresAt: number;
};

const initialState: TInitialState = {
  id: "",
  email: "",
  role: "",
  provider: "",
  name: "",
  photoUrl: "",
  accessToken: "",
  refreshToken: "",
  expiresAt: 0,
};

export const authSlice = createSlice({
  name: "auth",
  initialState,
  reducers: {
    setAuthInfo: (state, action) => {
      const payload = action.payload;
      state.id = payload.id || "";
      state.email = payload.email || "";
      state.role = payload.role || "";
      state.provider = payload.provider || "";
      state.name = payload.name || "";
      state.photoUrl = payload.photoUrl || "";
    },

    /** Stores a Supabase session and the user details inside it. */
    setSession: (state, action: PayloadAction<T_supabase_session>) => {
      const { access_token, refresh_token, expires_in, expires_at, user } =
        action.payload;
      const meta = user.user_metadata ?? {};
      state.accessToken = access_token;
      state.refreshToken = refresh_token;
      state.expiresAt =
        expires_at ?? Math.floor(Date.now() / 1000) + expires_in;
      state.id = user.id;
      state.email = user.email ?? "";
      state.role = meta.role ?? "";
      state.name = meta.full_name ?? "";
      state.photoUrl = meta.avatar_url ?? meta.picture ?? "";
    },

    removeAuthInfo: () => initialState,
  },
});

export const { setAuthInfo, setSession, removeAuthInfo } = authSlice.actions;
export const authReducer = authSlice.reducer;
