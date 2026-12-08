import { createSlice } from "@reduxjs/toolkit";

export type NavigationMode = "user" | "channel";

export type TInitialState = {
  id: string;
  email: string;
  role: string;
  provider: string;
  name: string;
  photoUrl: string;
};

const initialState: TInitialState = {
  id: "",
  email: "",
  role: "",
  provider: "",
  name: "",
  photoUrl: "",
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

    removeAuthInfo: (state) => {
      state.id = "";
      state.email = "";
      state.role = "";
      state.provider = "";
      state.name = "";
      state.photoUrl = "";
    },
  },
});

export const { setAuthInfo, removeAuthInfo } = authSlice.actions;
export const authReducer = authSlice.reducer;
