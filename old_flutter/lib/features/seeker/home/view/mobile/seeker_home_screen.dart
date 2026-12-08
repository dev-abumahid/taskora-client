import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/shared/constants/app_platform.dart';

import '../../../../../app/constants/app_constants.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/services/fcm_service.dart';
import '../../../../../core/services/storage_service.dart';
import '../../../../../routing/route_names.dart';
import '../../../../../shared/layouts/mobile_shell_scope.dart';
import '../../../../../shared/providers/nav_profile_provider.dart';
import '../../../../../shared/widgets/mobile/app_bars/primary_app_bar.dart';
import '../../../../common/fcm/fcm_token_repo.dart';
import '../../../../landing/model/category_model.dart';
import '../../../../landing/viewmodel/category_provider.dart';
import '../../../posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import '../../../service/active_bidding/view/mobile/widgets/active_bidding_card.dart';
import '../../../service/active_bidding/view_model/active_bidding_state.dart';
import '../../../service/active_bidding/view_model/active_bidding_view_model.dart';
import 'widgets/category_card.dart';
import 'widgets/popular_provides.dart';
import 'widgets/profile_incomplete_card.dart';
import 'widgets/request_service_card.dart';
import 'widgets/section_headline.dart';
import 'widgets/trust_bar.dart';

class SeekerHomeScreen extends ConsumerStatefulWidget {
  const SeekerHomeScreen({super.key});

  @override
  ConsumerState<SeekerHomeScreen> createState() => _SeekerHomeScreenState();
}

class _SeekerHomeScreenState extends ConsumerState<SeekerHomeScreen> {
  /*
  static final _dummyCategories = [
    _MobileCategory(
      category: CategoryItemModel(value: 'cleaning', level: 'Cleaning'),
      imageUrl:
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
      icon: FontAwesomeIcons.broomBall,
    ),
    _MobileCategory(
      category: CategoryItemModel(value: 'handyman', level: 'Handyman'),
      imageUrl:
          'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=800&q=80',
      icon: FontAwesomeIcons.screwdriverWrench,
    ),
    _MobileCategory(
      category: CategoryItemModel(value: 'moving', level: 'Moving'),
      imageUrl:
          'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80',
      icon: FontAwesomeIcons.briefcase,
    ),
    _MobileCategory(
      category: CategoryItemModel(value: 'gardening', level: 'Gardening'),
      imageUrl:
          'https://images.unsplash.com/photo-1599685315640-9c4c6f7a9a0a?w=800&q=80',
      icon: FontAwesomeIcons.seedling,
    ),
    _MobileCategory(
      category: CategoryItemModel(value: 'plumbing', level: 'Plumbing'),
      imageUrl:
          'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800&q=80',
      icon: FontAwesomeIcons.shieldHalved,
    ),
    _MobileCategory(
      category: CategoryItemModel(value: 'painting', level: 'Painting'),
      imageUrl:
          'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800&q=80',
      icon: FontAwesomeIcons.paintRoller,
    ),
  ];
  */

  @override
  void initState() {
    super.initState();

    _init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PrimaryAppBar(),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 20,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),

              ProfileIncompleteCard(
                onTap: () {
                  final shellScope = MobileShellScope.maybeOf(context);
                  if (shellScope != null) {
                    shellScope.goBranch(3);
                  } else {
                    context.go(RouteNames.settings);
                  }
                },
              ),

              const SizedBox(height: 20),

              RequestServiceCard(),

              const SizedBox(height: 20),

              TrustBar(),

              const SizedBox(height: 20),

              _buildActiveBidding(ref),

              _buildPopularCategories(),

              const SizedBox(height: 20),

              PopularProvides(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // Welcome Section
  // =========================
  Widget _buildWelcomeSection() {
    return Padding(
      padding: const EdgeInsets.all(20).copyWith(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Consumer(
            builder: (context, ref, child) {
              final profile = ref.watch(navProfileProvider).value;
              final name = [profile?.firstName, profile?.lastName]
                  .whereType<String>()
                  .where((part) => part.trim().isNotEmpty)
                  .join(' ');

              return Text(
                'Welcome back, ${name.isEmpty ? 'there' : name}',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            'What do you need done?',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: AppColors.textBlack,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // Active Bidding Section
  // =========================
  Widget _buildActiveBidding(WidgetRef ref) {
    final provider = ref.watch(activeBiddingProvider);

    return provider.when(
      data: (ActiveBiddingState state) {
        if (state.data.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeadline(
              title: 'Active Biddings',
              onTap: () =>
                  context.push('${RouteNames.seekerHome}/active-bidding'),
            ),
            const SizedBox(height: 16),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.data.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final service = state.data[index];

                return ActiveBiddingCard(
                  service: service,
                  onTap: () {
                    context.push(
                      '${RouteNames.seekerHome}/service/${service.id}',
                      extra: service.id,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }

  // =========================
  // Popular Categories Section
  // =========================
  Widget _buildPopularCategories() {
    final categories = ref.watch(featuredCategoryProvider);

    return categories.when(
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      data: (CategoryResponse data) {
        if (data.items.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeadline(
              title: 'Popular Categories',
              actionText: 'See all',
              onTap: () => context.push(RouteNames.seekerCategories),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 145,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: data.items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final cat = data.items[index];
                  return CategoryCard(
                    category: cat,
                    width: 135,
                    height: 145,
                    onTap: () => context.push(
                      RouteNames.postTask,
                      extra: cat,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      error: (error, stackTrace) => const SizedBox.shrink(),
    );

    /*
    // Dummy categories UI (commented out):
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeadline(title: 'Popular Categories'),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            spacing: 10,
            children: _dummyCategories
                .map(
                  (item) => _MobileCategoryCard(
                    item: item,
                    onTap: () =>
                        context.push(RouteNames.postTask, extra: item.category),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
    */
  }

  void _init() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(activeBiddingProvider.notifier);
      final request = GetRequestedServicesRequest(
        status: "bidding",
        limit: AppConstants.defaultLimitSize,
      );

      notifier.fetchServices(request);

      _updateFcmToken();
    });
  }

  Future<void> _updateFcmToken() async {
    try {
      final token = await FcmService().getFcmToken();
      final savedToken = await StorageService.getFcmToken();
      log('FCM Token: $token');
      if (token == null || token == savedToken) return;

      final platform = kIsWeb
          ? AppPlatform.web
          : Platform.isAndroid
          ? AppPlatform.android
          : AppPlatform.ios;

      final fcmRepo = ref.read(fcmRepoProvider);

      await fcmRepo.register(token, platform);
      await StorageService.saveFcmToken(token);
    } catch (e, st) {
      log('$runtimeType: Error updating FCM token', error: e, stackTrace: st);
    }
  }
}

/*
class _MobileCategory {
  final CategoryItemModel category;
  final String imageUrl;
  final FaIconData icon;

  const _MobileCategory({
    required this.category,
    required this.imageUrl,
    required this.icon,
  });
}

class _MobileCategoryCard extends StatelessWidget {
  final _MobileCategory item;
  final VoidCallback onTap;

  const _MobileCategoryCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDCE7F1)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14315B82),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    child: Image.network(
                      item.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFFE7F3FF),
                        child: Center(
                          child: FaIcon(
                            FontAwesomeIcons.image,
                            color: Color(0xFF0874F8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: -10,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: FaIcon(
                          item.icon,
                          size: 11,
                          color: const Color(0xFF0874F8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 12, 9, 9),
              child: Text(
                item.category.level,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF07134A),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/
