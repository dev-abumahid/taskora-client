import { Footer } from "@/components/shared/footer/footer";
import { NavBar } from "@/components/shared/nav-bar";
import { Outlet } from "react-router";

const MainLayout = () => {
  return (
    <div className="flex min-h-svh flex-col">
      <NavBar />
      <main className="flex-1">
        <Outlet />
      </main>
      <Footer />
    </div>
  );
};

export default MainLayout;
