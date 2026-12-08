import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/category_asset_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class PostTaskSection extends StatelessWidget {
  const PostTaskSection({super.key});

  static const _services = [
    _ServiceItem(
      id: '',
      title: 'Home Repairs',
      description: 'Fixing, installation, moving and more!',
      imageUrl:
          'https://images.unsplash.com/photo-1786295866816-89841e942221?fm=jpg&q=60&w=3000&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D',
    ),
    _ServiceItem(
      id: '',
      title: 'Cleaning',
      description: 'Home, office tidy and spotless.',
      imageUrl:
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400&q=80',
    ),
    _ServiceItem(
      id: '',
      title: 'Removals & Moving',
      description: 'Packing, moving and setup.',
      imageUrl:
          'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=400&q=80',
    ),
    _ServiceItem(
      id: '',
      title: 'Gardening',
      description: 'Lawn care, weeding and outdoor work.',
      imageUrl:
          'https://media.istockphoto.com/id/2207459890/photo/senior-man-watering-plants-in-a-garden.jpg?s=612x612&w=0&k=20&c=0EePjbUozD9E5EikFPfwwznUnBzgxis-RBJb8v_TVso=',
    ),
    _ServiceItem(
      id: '',
      title: 'Painting',
      description: 'Interior and exterior painting work.',
      imageUrl:
          'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=400&q=80',
    ),
    _ServiceItem(
      id: '',
      title: 'Plumbing',
      description: 'Repairs, installation and leak fixes.',
      imageUrl:
          'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=400&q=80',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
        vertical: isMobile ? AppDimens.xl2 : AppDimens.sectionSpacing,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              isMobile
                  ? _IntroContent(isMobile: isMobile)
                  : Expanded(flex: 4, child: _IntroContent(isMobile: isMobile)),
              SizedBox(
                width: isMobile ? 0 : AppDimens.xl3,
                height: isMobile ? AppDimens.xl2 : 0,
              ),
              isMobile
                  ? _ServiceGrid(isMobile: isMobile)
                  : Expanded(flex: 6, child: _ServiceGrid(isMobile: isMobile)),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroContent extends StatelessWidget {
  final bool isMobile;

  const _IntroContent({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'POST A TASK',
          style: ReferralFonts.poppins(
            color: const Color(0xFF0874F8),
            fontWeight: FontWeight.w800,
            fontSize: isMobile ? 13 : 15,
            letterSpacing: 2.2,
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
              height: 1.08,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Post your First Task\nin '),
              TextSpan(
                text: 'Minutes',
                style: TextStyle(color: Color(0xFF025FE0)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Turn your to-do list into done. Post a task and choose the right person for the job.',
          style: ReferralFonts.roboto(
            color: const Color(0xFF55607A),
            fontSize: isMobile ? 15 : 17,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        const _Benefit(
          icon: Icons.edit_note_rounded,
          text: 'Describe What You Need',
        ),
        const SizedBox(height: 12),
        const _Benefit(
          icon: Icons.tune_rounded,
          text: 'Set Your Budget',
        ),
        const SizedBox(height: 12),
        const _Benefit(
          icon: Icons.groups_rounded,
          text: 'Pick the best Tasker',
        ),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'Post your task',
          onPressed: () => context.go(RouteNames.postTask),
          color: const Color(0xFF0874F8),
          textColor: Colors.white,
          width: isMobile ? double.infinity : null,
          height: 42,
          postIcon: Icons.arrow_forward_rounded,
          fontWeight: FontWeight.w600,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          borderRadius: BorderRadius.circular(999),
        ),
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Benefit({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFEAF3FF),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              size: 20,
              color: const Color(0xFF0874F8),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Text(
            text,
            style: ReferralFonts.poppins(
              color: const Color(0xFF041256),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceGrid extends ConsumerWidget {
  final bool isMobile;

  const _ServiceGrid({required this.isMobile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(popularCategoriesProvider);
    final apiItems = categoriesAsync.value ?? [];

    final List<_ServiceItem> serviceItems;
    if (apiItems.isNotEmpty) {
      serviceItems = apiItems.take(6).map((cat) {
        final name =
            cat.level.trim().isNotEmpty ? cat.level.trim() : 'Category';
        final hasBanner = cat.bannerUrl != null &&
            cat.bannerUrl!.trim().isNotEmpty &&
            cat.bannerUrl!.startsWith('http');
        final imageUrl = hasBanner
            ? cat.bannerUrl!.trim()
            : CategoryAssetHelper.getWebBanner(name);

        String description = '';
        if (cat.marketingServiceList != null &&
            cat.marketingServiceList!.isNotEmpty) {
          final lines = cat.marketingServiceList!
              .split(RegExp(r'[\n\r,]+'))
              .map((e) => e.trim().replaceAll(RegExp(r'^[-•*]\s*'), ''))
              .where((e) => e.isNotEmpty)
              .take(3)
              .toList();
          description = lines.join(', ');
        }
        if (description.isEmpty) {
          description = 'Professional $name services near you.';
        }

        return _ServiceItem(
          id: cat.value,
          title: name,
          description: description,
          imageUrl: imageUrl,
        );
      }).toList();
    } else {
      serviceItems = PostTaskSection._services;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: serviceItems.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: AppDimens.md,
        mainAxisSpacing: AppDimens.md,
        childAspectRatio: isMobile ? 3.4 : 2.8,
      ),
      itemBuilder: (context, index) {
        return _ServiceCard(item: serviceItems[index]);
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final _ServiceItem item;

  const _ServiceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (item.id.isNotEmpty) {
            context.push(
              RouteNames.categoryDetails.replaceFirst(':categoryId', item.id),
              extra: {'categoryName': item.title},
            );
          }
        },
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.smMd),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            border: Border.all(color: const Color(0xFFE3E7EF)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14041256),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                child: SizedBox(
                  width: 128,
                  height: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: item.imageUrl,
                    fit: BoxFit.cover,
                    imageBuilder: (context, imageProvider) => Image(
                      image: imageProvider,
                      fit: BoxFit.cover,
                      width: 128,
                      height: double.infinity,
                    ),
                    placeholder: (context, url) => const ColoredBox(
                      color: AppColors.primaryLight,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => const ColoredBox(
                      color: AppColors.primaryLight,
                      child: Center(
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ReferralFonts.poppins(
                        color: const Color(0xFF041256),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ReferralFonts.roboto(
                        color: const Color(0xFF55607A),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceItem {
  final String id;
  final String title;
  final String description;
  final String imageUrl;

  const _ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
  });
}
