import { configureStore } from "@reduxjs/toolkit";
import {
  FLUSH,
  PAUSE,
  PERSIST,
  persistReducer,
  persistStore,
  PURGE,
  REGISTER,
  REHYDRATE,
} from "redux-persist";
import storageModule from "redux-persist/lib/storage";
import { baseApi } from "./baseApi";
import { authReducer } from "./features/auth.slice";

// Type-safe default export resolution for redux-persist/lib/storage
const storage =
  typeof storageModule === "object" && "default" in storageModule
    ? (storageModule as { default: typeof storageModule }).default
    : storageModule;

const persistConfig = {
  key: "store",
  storage,
};

const authPersistReducer = persistReducer(persistConfig, authReducer);

export const store = configureStore({
  reducer: {
    [baseApi.reducerPath]: baseApi.reducer,
    auth: authPersistReducer,
  },
  middleware: (getDefaultMiddlewares) =>
    getDefaultMiddlewares({
      serializableCheck: {
        ignoredActions: [FLUSH, REHYDRATE, PAUSE, PERSIST, PURGE, REGISTER],
      },
    }).concat(baseApi.middleware),
});

export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;
export const persist_store = persistStore(store);
