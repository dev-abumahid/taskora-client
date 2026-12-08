import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/initials_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/company_logo.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class Sidebar extends ConsumerStatefulWidget {
  final List<SidebarItem> items;
  final List<ActionItem> actionItems;
  final String currentLocation;
  final bool isMobileOrTablet;
  final bool showUserInfo;
  final bool showBecomeProvider;

  const Sidebar({
    super.key,
    required this.items,
    required this.currentLocation,
    this.actionItems = const [],
    required this.isMobileOrTablet,
    this.showUserInfo = true,
    this.showBecomeProvider = true,
  });

  @override
  ConsumerState<Sidebar> createState() => _SidebarState();
}

// ── Fixed: State class extends ConsumerState ───────────────────────
class _SidebarState extends ConsumerState<Sidebar> {
  final Set<String> _expandedItems = {};

  @override
  void initState() {
    super.initState();
    _expandCurrentRoute();
  }

  @override
  void didUpdateWidget(Sidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLocation != widget.currentLocation) {
      _expandCurrentRoute();
    }
  }

  void _expandCurrentRoute() {
    for (var item in widget.items) {
      if (item.subItems != null &&
          item.label != 'Referral Program' &&
          widget.currentLocation.startsWith(item.route)) {
        _expandedItems.add(item.label);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ── Fixed: Watching provider inside the build method ───────────
    final authAsync = ref.watch(authViewmodelProvider);
    bool hasSupabaseSession = false;
    try {
      hasSupabaseSession =
          sb.Supabase.instance.client.auth.currentSession != null;
    } catch (_) {}
    final isAuthenticated =
        (authAsync.value?.isAuthenticated ?? false) || hasSupabaseSession;

    final navProfileAsync = ref.watch(navProfileProvider);
    final navProfile = navProfileAsync.value;

    final String firstName = navProfile?.firstName ?? '';
    final String lastName = navProfile?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();

    final initials = getInitials(firstName: firstName, lastName: lastName);

    return Container(
      width: widget.isMobileOrTablet ? double.infinity : AppDimens.sidebarWidth,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(style: BorderStyle.none, width: 0),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: AppDimens.xl,
        horizontal: AppDimens.md,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Header Area (Only on Mobile/Tablet) ──────────
              if (widget.isMobileOrTablet) ...[
                Row(
                  children: [
                    const CompanyLogo(
                      isTransparent: false,
                      isTextBlack: true,
                      iconSize: 32,
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.error),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.md),
                if (widget.showUserInfo) ...[
                  // ── Integrated custom ProfilePic matching your spec ──
                  ProfilePic(
                    imageUrl: navProfile?.avatarUrl ?? '',
                    placeholder: firstName.isNotEmpty ? firstName : 'User',
                    initials: initials,
                    width: 64,
                    height: 64,
                    imageCircular: true,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  Text(
                    fullName.isNotEmpty ? fullName : 'User Profile',
                    style: const TextStyle(
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.xs),
                  Text(
                    navProfile?.email ?? '',
                    style: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  const Divider(color: AppColors.divider, thickness: 1),
                  const SizedBox(height: AppDimens.md),
                ],
              ],
              ...widget.items.map((item) {
                final isExpanded = _expandedItems.contains(item.label);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSidebarTile(context, item),
                    if (item.subItems != null && isExpanded)
                      ...item.subItems!.map(
                        (subItem) => Padding(
                          padding: const EdgeInsets.only(left: AppDimens.md),
                          child: _buildSidebarTile(context, subItem),
                        ),
                      ),
                  ],
                );
              }),
              ...widget.actionItems.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
                  child: _buildActionTile(item),
                );
              }),
              if ((widget.isMobileOrTablet ||
                      LayoutUtils.isMobileOrTablet(context)) &&
                  widget.showBecomeProvider &&
                  !isAuthenticated) ...[
                const SizedBox(height: AppDimens.lg),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: 'Become Provider',
                    onPressed: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.becomeProvider);
                    },
                    height: 44,
                    color: AppColors.primaryNew,
                    textColor: Colors.white,
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w600,
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarTile(BuildContext context, SidebarItem item) {
    final selected =
        widget.currentLocation == item.route ||
        (item.subItems != null &&
            widget.currentLocation.startsWith(item.route));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (item.subItems != null) {
              setState(() {
                if (_expandedItems.contains(item.label)) {
                  _expandedItems.remove(item.label);
                } else {
                  _expandedItems.add(item.label);
                }
              });
              return;
            }
            if (widget.isMobileOrTablet) {
              Navigator.pop(context); // Close drawer on redirect
            }
            context.go(item.route);
          },
          child: Container(
            decoration: BoxDecoration(
              color: selected
                  ? const Color.fromRGBO(250, 250, 250, 1)
                  : Colors.transparent,
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 32,
                  color: selected ? AppColors.primary : Colors.transparent,
                ),
                const SizedBox(width: AppDimens.sm),
                SizedBox(
                  width: AppDimens.iconMd,
                  height: AppDimens.iconMd,
                  child: Center(
                    child: ReusableSvgImage(
                      assetPath: item.icon,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      width: AppDimens.iconMd,
                      height: AppDimens.iconMd,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimens.sm),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                if (item.subItems != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: () {
                      setState(() {
                        if (_expandedItems.contains(item.label)) {
                          _expandedItems.remove(item.label);
                        } else {
                          _expandedItems.add(item.label);
                        }
                      });
                    },
                    icon: Icon(
                      _expandedItems.contains(item.label)
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile(ActionItem item) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => item.onTap?.call(),
        child: Row(
          children: [
            Container(width: 4, height: 32, color: Colors.transparent),
            const SizedBox(width: AppDimens.sm),
            SizedBox(
              width: AppDimens.iconMd,
              height: AppDimens.iconMd,
              child: Center(
                child: ReusableSvgImage(
                  assetPath: item.icon,
                  color: item.iconColor,
                  width: AppDimens.iconMd,
                  height: AppDimens.iconMd,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: item.textColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SidebarItem {
  final String label;
  final String icon;
  final String route;
  final List<SidebarItem>? subItems;
  const SidebarItem(this.label, this.icon, this.route, {this.subItems});
}

class ActionItem {
  final String label;
  final String icon;
  final Color? iconColor;
  final Color? textColor;
  final VoidCallback? onTap;
  const ActionItem({
    required this.label,
    required this.icon,
    this.iconColor,
    this.textColor = AppColors.textSecondary,
    required this.onTap,
  });
}
