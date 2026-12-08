import { StrictMode } from "react";
import { createRoot } from "react-dom/client";

import { ThemeProvider } from "@/components/theme-provider.tsx";
import { Provider } from "react-redux";
import { RouterProvider } from "react-router";
import { PersistGate } from "redux-persist/integration/react";
import { persist_store, store } from "./redux/store";
import { TooltipProvider } from "./components/ui/tooltip";
import "./index.css";
import { mainRouter } from "./routes/main-router";

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <PersistGate loading={null} persistor={persist_store}>
      <Provider store={store}>
        <ThemeProvider>
          <TooltipProvider>
            <RouterProvider router={mainRouter} />
          </TooltipProvider>
        </ThemeProvider>
      </Provider>
    </PersistGate>
  </StrictMode>,
);
