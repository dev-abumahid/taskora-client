import { Button } from "@/components/ui/button";
import {
  Sheet,
  SheetClose,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
} from "@/components/ui/sheet";
import { Menu } from "lucide-react";
import { BecomeProviderButton, RequestServiceButton } from "./nav-bar-actions";
import { NavBarLink } from "./nav-bar-link";
import { NAV_LINKS } from "./nav-links";

type NavBarMobileMenuProps = {
  hideRequestService?: boolean;
  /** Signed-in users get the account menu instead of these buttons. */
  isSignedIn?: boolean;
};

/** Hamburger + slide-in drawer holding the links hidden below the xl breakpoint. */
export function NavBarMobileMenu({
  hideRequestService = false,
  isSignedIn = false,
}: NavBarMobileMenuProps) {
  return (
    <Sheet>
      <SheetTrigger asChild>
        <Button
          variant="ghost"
          size="icon-lg"
          className="xl:hidden"
          aria-label="Open menu"
        >
          <Menu className="size-6" />
        </Button>
      </SheetTrigger>
      <SheetContent side="left" className="w-72">
        <SheetHeader>
          <SheetTitle>
            <img src="/logo.svg" alt="Taskora" className="h-8 w-auto" />
          </SheetTitle>
          <SheetDescription className="sr-only">
            Site navigation
          </SheetDescription>
        </SheetHeader>
        <nav className="flex flex-col gap-1 px-4">
          {NAV_LINKS.map((link) => (
            <SheetClose key={link.to} asChild>
              <NavBarLink {...link} className="px-3 py-2.5" />
            </SheetClose>
          ))}
        </nav>
        {!isSignedIn && (
          <div className="mt-auto flex flex-col gap-2 p-4">
            {!hideRequestService && (
              <SheetClose asChild>
                <RequestServiceButton className="w-full" />
              </SheetClose>
            )}
            <SheetClose asChild>
              <BecomeProviderButton className="w-full" />
            </SheetClose>
          </div>
        )}
      </SheetContent>
    </Sheet>
  );
}
