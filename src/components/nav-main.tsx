import {
  Collapsible,
  CollapsibleContent,
  CollapsibleTrigger,
} from "@/components/ui/collapsible";
import {
  SidebarGroup,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarMenuSub,
  SidebarMenuSubButton,
  SidebarMenuSubItem,
  useSidebar,
} from "@/components/ui/sidebar";
import { ChevronRightIcon } from "lucide-react";
import { Link, useLocation } from "react-router";

type NavItem = {
  title: string;
  url: string;
  icon?: React.ReactNode;
  items?: {
    title: string;
    url: string;
  }[];
};

// Flat full-width row; when active: muted background, dark text,
// primary-colored icon and a primary bar on the left edge.
const menuButtonClass =
  "relative h-10 gap-3 rounded-none px-3 text-muted-foreground hover:bg-muted hover:text-foreground data-active:bg-muted data-active:font-medium data-active:text-foreground data-active:[&>svg]:text-primary before:absolute before:inset-y-0 before:left-0 before:w-[5px] before:bg-primary before:opacity-0 data-active:before:opacity-100";

/** True for the item's own route and any route nested under it. */
function matchesPath(pathname: string, url: string) {
  if (!url || url === "#") return false;
  return pathname === url || pathname.startsWith(`${url}/`);
}

/**
 * URL of the one item to highlight: the longest URL matching the current
 * path. Without this, a parent route such as "/dashboard/provider"
 * (Overview) would also match every page nested under it.
 */
function findActiveUrl(pathname: string, items: NavItem[]) {
  const urls = items.flatMap((item) => [
    item.url,
    ...(item.items?.map((sub) => sub.url) ?? []),
  ]);
  return urls
    .filter((url) => matchesPath(pathname, url))
    .reduce<string | null>(
      (best, url) => (!best || url.length > best.length ? url : best),
      null,
    );
}

export function NavMain({ items }: { items: NavItem[] }) {
  const { pathname } = useLocation();
  const activeUrl = findActiveUrl(pathname, items);
  const { isMobile, setOpenMobile } = useSidebar();
  // On mobile the sidebar is a drawer: close it once a page is chosen.
  const closeMobile = () => {
    if (isMobile) setOpenMobile(false);
  };

  return (
    <SidebarGroup>
      <SidebarMenu className="gap-1">
        {items.map((item) => {
          if (!item.items?.length) {
            return (
              <SidebarMenuItem key={item.title}>
                <SidebarMenuButton
                  asChild
                  tooltip={item.title}
                  isActive={item.url === activeUrl}
                  className={menuButtonClass}
                >
                  <Link to={item.url} onClick={closeMobile}>
                    {item.icon}
                    <span>{item.title}</span>
                  </Link>
                </SidebarMenuButton>
              </SidebarMenuItem>
            );
          }

          const isGroupActive = item.items.some(
            (sub) => sub.url === activeUrl,
          );

          return (
            <Collapsible
              key={item.title}
              asChild
              defaultOpen={isGroupActive}
              className="group/collapsible"
            >
              <SidebarMenuItem>
                <CollapsibleTrigger asChild>
                  <SidebarMenuButton
                    tooltip={item.title}
                    isActive={isGroupActive}
                    className={menuButtonClass}
                  >
                    {item.icon}
                    <span>{item.title}</span>
                    <ChevronRightIcon className="ml-auto transition-transform duration-200 group-data-[state=open]/collapsible:rotate-90" />
                  </SidebarMenuButton>
                </CollapsibleTrigger>
                <CollapsibleContent>
                  <SidebarMenuSub>
                    {item.items.map((subItem) => (
                      <SidebarMenuSubItem key={subItem.title}>
                        <SidebarMenuSubButton
                          asChild
                          isActive={subItem.url === activeUrl}
                          className="text-muted-foreground hover:bg-muted hover:text-foreground data-active:bg-transparent data-active:font-medium data-active:text-primary"
                        >
                          <Link to={subItem.url} onClick={closeMobile}>
                            <span>{subItem.title}</span>
                          </Link>
                        </SidebarMenuSubButton>
                      </SidebarMenuSubItem>
                    ))}
                  </SidebarMenuSub>
                </CollapsibleContent>
              </SidebarMenuItem>
            </Collapsible>
          );
        })}
      </SidebarMenu>
    </SidebarGroup>
  );
}
