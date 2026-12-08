import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { useLogout } from "@/hooks/use-logout";
import { roleHome } from "@/lib/auth-redirect";
import { useAppSelector } from "@/redux/hooks";
import { LayoutDashboard, LogOut } from "lucide-react";
import { Link } from "react-router";

function initials(name: string, email: string) {
  const source = name.trim() || email;
  const parts = source.split(/[\s@._-]+/).filter(Boolean);
  return (parts[0]?.[0] ?? "") + (parts[1]?.[0] ?? "") || "U";
}

/** Signed-in user's avatar with a Dashboard / Logout menu. */
export function NavBarUserMenu() {
  const { name, email, photoUrl, role } = useAppSelector((state) => state.auth);
  const { signOut, isLoading } = useLogout();

  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        aria-label="Open account menu"
        className="rounded-full focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-none"
      >
        <Avatar size="lg">
          <AvatarImage src={photoUrl || undefined} alt={name || email} />
          <AvatarFallback className="bg-primary font-heading text-sm font-semibold text-primary-foreground uppercase">
            {initials(name, email)}
          </AvatarFallback>
        </Avatar>
      </DropdownMenuTrigger>

      <DropdownMenuContent align="end" className="w-56">
        <DropdownMenuLabel className="space-y-0.5 py-2">
          {name && (
            <p className="truncate text-sm font-semibold text-foreground">
              {name}
            </p>
          )}
          <p className="truncate font-normal">{email}</p>
        </DropdownMenuLabel>
        <DropdownMenuSeparator />
        <DropdownMenuItem asChild className="cursor-pointer py-2">
          <Link to={roleHome(role)}>
            <LayoutDashboard />
            Dashboard
          </Link>
        </DropdownMenuItem>
        <DropdownMenuItem
          variant="destructive"
          className="cursor-pointer py-2"
          disabled={isLoading}
          onSelect={() => void signOut()}
        >
          <LogOut />
          Logout
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
