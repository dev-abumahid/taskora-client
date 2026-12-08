import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/common/category/viewmodel/category_assets_provider.dart';
import 'package:service_marketplace_au_frontend/features/common/category/viewmodel/category_skills_services_provider.dart';
import 'package:service_marketplace_au_frontend/features/common/category/viewmodel/providers_browse_provider.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/jobs_query_params.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/jobs_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/features/common/faq/faq_accordion.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/app_loader.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/provider_card.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_card.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

class CategoryDetailsPage extends ConsumerStatefulWidget {
  final String categoryId;
  final String categoryName;

  const CategoryDetailsPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  ConsumerState<CategoryDetailsPage> createState() =>
      _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends ConsumerState<CategoryDetailsPage> {
  final ScrollController _jobsScrollController = ScrollController();
  final ScrollController _providersScrollController = ScrollController();

  bool _canScrollJobsLeft = false;
  bool _canScrollJobsRight = false; // Start false, update after layout
  bool _canScrollProvidersLeft = false;
  bool _canScrollProvidersRight = false; // Start false, update after layout

  static const double _jobCardWidth = 280.0;
  static const double _providerCardWidth = 280.0;
  static const double _cardSpacing = 16.0;

  @override
  void initState() {
    super.initState();
    _jobsScrollController.addListener(_updateJobsScrollButtons);
    _providersScrollController.addListener(_updateProvidersScrollButtons);
  }

  void _updateJobsScrollButtons() {
    if (!_jobsScrollController.hasClients) return;
    final position = _jobsScrollController.position;
    final canScrollLeft = position.pixels > 0;
    final canScrollRight = position.pixels < position.maxScrollExtent;

    if (canScrollLeft != _canScrollJobsLeft ||
        canScrollRight != _canScrollJobsRight) {
      setState(() {
        _canScrollJobsLeft = canScrollLeft;
        _canScrollJobsRight = canScrollRight;
      });
    }
  }

  void _updateProvidersScrollButtons() {
    if (!_providersScrollController.hasClients) return;
    final position = _providersScrollController.position;
    final canScrollLeft = position.pixels > 0;
    final canScrollRight = position.pixels < position.maxScrollExtent;

    if (canScrollLeft != _canScrollProvidersLeft ||
        canScrollRight != _canScrollProvidersRight) {
      setState(() {
        _canScrollProvidersLeft = canScrollLeft;
        _canScrollProvidersRight = canScrollRight;
      });
    }
  }

  @override
  void didUpdateWidget(covariant CategoryDetailsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryId != widget.categoryId) {
      ref.invalidate(categoryDetailsProvider(widget.categoryId));
      ref.invalidate(providersBrowseProvider(widget.categoryId));
    }
  }

  @override
  void dispose() {
    _jobsScrollController.dispose();
    _providersScrollController.dispose();
    super.dispose();
  }

  void _scrollJobs(double step) {
    _jobsScrollController.animateTo(
      (_jobsScrollController.offset + step).clamp(0.0, double.infinity),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollProviders(double step) {
    _providersScrollController.animateTo(
      (_providersScrollController.offset + step).clamp(0.0, double.infinity),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref
        .watch(authViewmodelProvider)
        .maybeWhen(data: (s) => s, orElse: () => null);
    final isLoggedIn = authState?.isAuthenticated ?? false;
    final isProvider = authState?.authResponse?.user.role == 'provider';
    final navRole = isProvider ? NavBarRole.provider : NavBarRole.seeker;

    final categoryDetailsAsync = ref.watch(categoryDetailsProvider(widget.categoryId));
    final skillsServicesAsync = ref.watch(
      categorySkillsServicesProvider(widget.categoryName),
    );
    final jobsAsync = ref.watch(
      jobsProvider(
        JobsQueryParams(
          categoryId: widget.categoryId,
          limit: AppConstants.defaultLimitSize,
        ),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateJobsScrollButtons();
        _updateProvidersScrollButtons();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          if (isLoggedIn) LoggedInNavBar(role: navRole) else const WebNavBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Hero Section ─────────────────────────────────────────
                  // Uses server cover image from GET /api/categories/{id}
                  categoryDetailsAsync.when(
                    data: (details) {
                      final coverUrl = (details.cover != null && details.cover!.isNotEmpty)
                          ? details.cover
                          : (details.bannerUrl != null && details.bannerUrl!.isNotEmpty
                              ? details.bannerUrl
                              : null);
                      return _buildHero(
                        coverUrl: coverUrl,
                        categoryName: details.name.isNotEmpty ? details.name : widget.categoryName,
                        isProvider: isProvider,
                      );
                    },
                    loading: () => _buildHeroShimmer(),
                    error: (e, st) => _buildHero(
                      coverUrl: null,
                      useGradientFallback: true,
                      isProvider: isProvider,
                    ),
                  ),

                  // ── Skills (from GET /api/categories/{id}, fallback to local JSON) ──────
                  categoryDetailsAsync.when(
                    data: (details) {
                      final skills = details.skills.isNotEmpty
                          ? details.skills
                          : (skillsServicesAsync.value?.skills ?? []);
                      if (skills.isEmpty) return const SizedBox.shrink();
                      return _buildSkillsSection(skills);
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.all(AppDimens.xl2),
                      child: AppLoader(),
                    ),
                    error: (e, st) {
                      final localSkills = skillsServicesAsync.value?.skills ?? [];
                      if (localSkills.isNotEmpty) {
                        return _buildSkillsSection(localSkills);
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // ── Specific Services + subCover (from GET /api/categories/{id}) ────────────
                  categoryDetailsAsync.when(
                    data: (details) {
                      final services = details.marketingServiceList.isNotEmpty
                          ? details.marketingServiceList
                          : (skillsServicesAsync.value?.services ?? []);
                      if (services.isEmpty) return const SizedBox.shrink();
                      final subCover = (details.subCover != null && details.subCover!.isNotEmpty)
                          ? details.subCover
                          : (details.bannerUrl != null && details.bannerUrl!.isNotEmpty
                              ? details.bannerUrl
                              : null);
                      return _buildServicesSection(
                        services: services,
                        subCoverUrl: subCover,
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (e, st) {
                      final localServices = skillsServicesAsync.value?.services ?? [];
                      if (localServices.isNotEmpty) {
                        return _buildServicesSection(
                          services: localServices,
                          subCoverUrl: null,
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // ── Jobs Near You ────────────────────────────────────────
                  _buildJobsSection(jobsAsync),

                  // ── Available Providers ──────────────────────────────────
                  if (!isProvider) _buildProvidersSection(),

                  // ── FAQ ──────────────────────────────────────────────────
                  _buildFaqSection(),

                  const WebFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero ────────────────────────────────────────────────────────────────────
  // coverUrl  → live server URL from GET /api/categories/{id}/assets (.cover)
  // null      → use placeholder Unsplash image (server returned empty string)
  // useGradientFallback=true → server errored, use branded gradient instead

  Widget _buildHero({
    String? coverUrl,
    String? categoryName,
    bool useGradientFallback = false,
    bool isProvider = false,
  }) {
    const heroHeight = 550.0;
    final effectiveName = (categoryName != null && categoryName.isNotEmpty)
        ? categoryName
        : widget.categoryName;

    // When server returns a real URL use it directly.
    // When server returned empty string use a generic placeholder.
    // When server errored (useGradientFallback) skip the image entirely.
    final displayCover = useGradientFallback
        ? null
        : (coverUrl == null || coverUrl.isEmpty
              ? 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?q=80&w=2070&auto=format&fit=crop'
              : coverUrl);

    return SizedBox(
      width: double.infinity,
      height: heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background: server image OR branded gradient fallback
          if (displayCover != null)
            CachedNetworkImage(
              imageUrl: displayCover,
              fit: BoxFit.cover,
              width: double.infinity,
              height: heroHeight,
              placeholder: (context, url) => _buildHeroShimmer(),
              errorWidget: (context, url, error) => _buildGradientBackground(),
            )
          else
            _buildGradientBackground(),

          // Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimens.landingMaxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pageHPadding,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$effectiveName Services',
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    Text(
                      'Expert solutions for every '
                      '${effectiveName.toLowerCase()} need. '
                      'Connect with vetted, local professionals to solve '
                      'your emergencies or plan your next home upgrade.',
                      style: const TextStyle(
                        fontSize: AppDimens.fontMdLg,
                        color: Colors.white70,
                        height: 1.6,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimens.xl2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Hide "Post your task" for providers — they can't post tasks
                        if (!isProvider) ...[
                          PrimaryButton(
                            label: 'Post your task',
                            width: null,
                            height: 50,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.xl,
                              vertical: AppDimens.md,
                            ),
                            postIcon: Icons.arrow_forward_rounded,
                            onPressed: () => context.push(RouteNames.postTask),
                          ),
                          const SizedBox(width: AppDimens.md),
                        ],
                        // "Browse All Services" — visible to everyone
                        SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () => context.push(
                              RouteNames.browseServices,
                              extra: {
                                'categoryId': widget.categoryId,
                                'initialCategoryName': widget.categoryName,
                              },
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.xl,
                                vertical: AppDimens.md,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusMd,
                                ),
                              ),
                            ),
                            child: const Text('Browse All Services'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroShimmer() {
    return Container(
      width: double.infinity,
      height: 620,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
        ),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }

  /// Branded gradient used when no cover image is available from the server.
  Widget _buildGradientBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.7),
            const Color(0xFF0D47A1),
          ],
        ),
      ),
    );
  }

  // ── Skills ──────────────────────────────────────────────────────────────────

  Widget _buildSkillsSection(List<String> skills) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.xl2,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Skills',
                style: TextStyle(
                  fontSize: AppDimens.fontXl,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.lg),
              Wrap(
                spacing: AppDimens.sm,
                runSpacing: AppDimens.sm,
                children: skills.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.lg,
                      vertical: AppDimens.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppDimens.fontSm,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Specific Services + subCover ────────────────────────────────────────────

  Widget _buildServicesSection({
    required List<String> services,
    String? subCoverUrl,
  }) {
    final displaySubCover = (subCoverUrl == null || subCoverUrl.isEmpty)
        ? 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?q=80&w=2069&auto=format&fit=crop'
        : subCoverUrl;

    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    // 1. Build the sub-cover image widget
    final subCoverImageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusXl),
      child: CachedNetworkImage(
        imageUrl: displaySubCover,
        height: 340,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 340,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusXl),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => const SizedBox.shrink(),
      ),
    );

    // 2. Build the services list container
    final List<Widget> serviceItems = [
      ...services
          .take(5)
          .map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.sm),
              child: _ServiceRow(label: s),
            ),
          ),
      if (services.length > 5)
        Padding(
          padding: const EdgeInsets.only(top: AppDimens.xs),
          child: _ServiceRow(
            label: '...And many more specialized services',
            muted: true,
          ),
        ),
    ];

    return Container(
      width: double.infinity,
      color: const Color(0xFFFFFDE7), // Pale yellow background
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.xl3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: isMobileOrTablet
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Our Specific ${widget.categoryName} Services',
                      style: const TextStyle(
                        fontSize: AppDimens.fontXl,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.xs),
                    Text(
                      'Our matching services for ${widget.categoryName.toLowerCase()}',
                      style: const TextStyle(
                        fontSize: AppDimens.fontMd,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    subCoverImageWidget, // <-- Placed right after subtitle on mobile
                    const SizedBox(height: AppDimens.xl),
                    ...serviceItems,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Our Specific ${widget.categoryName} Services',
                            style: const TextStyle(
                              fontSize: AppDimens.fontXl,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.xs),
                          Text(
                            'Our matching services for ${widget.categoryName.toLowerCase()}',
                            style: const TextStyle(
                              fontSize: AppDimens.fontMd,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.xl),
                          ...serviceItems,
                        ],
                      ),
                    ),
                    const SizedBox(width: AppDimens.xl2),
                    Expanded(
                      child: subCoverImageWidget,
                    ), // <-- Placed on the right for desktop
                  ],
                ),
        ),
      ),
    );
  }
  // ── Jobs Near You ───────────────────────────────────────────────────────────

  Widget _buildJobsSection(AsyncValue<dynamic> jobsAsync) {
    final jobs = jobsAsync.value?.items as List? ?? [];

    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.xl3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                alignment: CrossAxisAlignment.start,
                title: '${widget.categoryName} Services Near You',
                subtitle:
                    '${widget.categoryName} jobs posted by people near you',
                showViewAll: false,
              ),
              const SizedBox(height: AppDimens.xl2),

              if (jobsAsync.isLoading)
                const SizedBox(
                  height: 250,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (jobs.isEmpty)
                const SizedBox(
                  height: 250,
                  child: Center(child: Text('No jobs found near you.')),
                )
              else
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 250,
                      child: SingleChildScrollView(
                        controller: _jobsScrollController,
                        scrollDirection: Axis.horizontal,
                        // Removed clipBehavior: Clip.none
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(jobs.length, (index) {
                            final job = jobs[index];
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == jobs.length - 1
                                    ? 0
                                    : _cardSpacing,
                              ),
                              child: SizedBox(
                                width: _jobCardWidth,
                                child: TaskCard(
                                  category: job.category as String? ?? '',
                                  budget: job.budget as String? ?? '',
                                  title: job.title as String? ?? '',
                                  description: job.description as String? ?? '',
                                  location: job.location as String? ?? '',
                                  timeAgo: job.time as String? ?? '',
                                  onTap: () {
                                    final isAuth =
                                        ref
                                            .read(authViewmodelProvider)
                                            .value
                                            ?.isAuthenticated ==
                                        true;
                                    if (!isAuth) {
                                      context.go(RouteNames.login);
                                    } else {
                                      final isProviderRole =
                                          ref
                                              .read(authViewmodelProvider)
                                              .value
                                              ?.authResponse
                                              ?.user
                                              .role ==
                                          'provider';
                                      if (isProviderRole) {
                                        context.push(
                                          RouteNames.providerFeedDetails
                                              .replaceFirst(
                                                ':feedId',
                                                job.id as String,
                                              ),
                                        );
                                      } else {
                                        context.push(
                                          RouteNames.taskPreview.replaceFirst(
                                            ':taskId',
                                            job.id as String,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    // Left arrow
                    if (_canScrollJobsLeft)
                      Positioned(
                        left: -24,
                        child: _ArrowButton(
                          icon: Icons.chevron_left,
                          onTap: () =>
                              _scrollJobs(-(_jobCardWidth + _cardSpacing)),
                        ),
                      ),
                    // Right arrow
                    if (_canScrollJobsRight)
                      Positioned(
                        right: -24,
                        child: _ArrowButton(
                          icon: Icons.chevron_right,
                          onTap: () =>
                              _scrollJobs(_jobCardWidth + _cardSpacing),
                        ),
                      ),
                  ],
                ),

              if (jobs.isNotEmpty) ...[
                const SizedBox(height: AppDimens.xl2),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(
                      RouteNames.browseServices,
                      extra: {
                        'categoryId': widget.categoryId,
                        'initialCategoryName': widget.categoryName,
                      },
                    ),
                    icon: const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                    iconAlignment: IconAlignment.end,
                    label: const Text(
                      'View All',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.cardBorder),
                      backgroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.xl,
                        vertical: AppDimens.smMd,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusFull,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Available Providers ─────────────────────────────────────────────────────

  Widget _buildProvidersSection() {
    final providersAsync = ref.watch(
      providersBrowseProvider(widget.categoryId),
    );
    final providers = providersAsync.value?.data.items ?? [];

    return Container(
      width: double.infinity,
      color: AppColors.primaryLight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.xl3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                alignment: CrossAxisAlignment.start,
                title: 'Available Providers',
                subtitle:
                    'Available providers for ${widget.categoryName.toLowerCase()} near you',
                showViewAll: false,
              ),
              const SizedBox(height: AppDimens.xl2),

              if (providersAsync.isLoading)
                const SizedBox(
                  height: 320,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (providers.isEmpty)
                const SizedBox(
                  height: 320,
                  child: Center(child: Text('No providers found.')),
                )
              else
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 320,
                      child: SingleChildScrollView(
                        controller: _providersScrollController,
                        scrollDirection: Axis.horizontal,
                        // Removed clipBehavior: Clip.none
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(providers.length, (index) {
                            final item = providers[index];
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == providers.length - 1
                                    ? 0
                                    : _cardSpacing,
                              ),
                              child: SizedBox(
                                width: _providerCardWidth,
                                child: ProviderCard(
                                  providerId: item.id,
                                  name: item.name,
                                  trade: item.category ?? widget.categoryName,
                                  rating:
                                      double.tryParse(item.avgRating ?? '0') ??
                                      0,
                                  location: item.state ?? 'Unknown',
                                  rate:
                                      '${currencyFormat("AUD", item.ratePerHourWeekday?.toDouble() ?? 0)}/ hr',
                                  jobSuccess:
                                      int.tryParse(
                                        item.jobSuccessRate ?? '0',
                                      ) ??
                                      0,
                                  avatarUrl: item.avatarUrl,
                                  onViewProfile: () => context.push(
                                    RouteNames.providerProfile.replaceFirst(
                                      ':providerId',
                                      item.id,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    // Left arrow
                    if (_canScrollProvidersLeft)
                      Positioned(
                        left: -24,
                        child: _ArrowButton(
                          icon: Icons.chevron_left,
                          onTap: () => _scrollProviders(
                            -(_providerCardWidth + _cardSpacing),
                          ),
                        ),
                      ),
                    // Right arrow
                    if (_canScrollProvidersRight)
                      Positioned(
                        right: -24,
                        child: _ArrowButton(
                          icon: Icons.chevron_right,
                          onTap: () => _scrollProviders(
                            _providerCardWidth + _cardSpacing,
                          ),
                        ),
                      ),
                  ],
                ),

              if (providers.isNotEmpty) ...[
                const SizedBox(height: AppDimens.xl2),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(
                      RouteNames.browseProviders,
                      extra: {
                        'categoryId': widget.categoryId,
                        'initialCategoryName': widget.categoryName,
                      },
                    ),
                    icon: const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                    iconAlignment: IconAlignment.end,
                    label: const Text(
                      'See All Providers',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.cardBorder),
                      backgroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.xl,
                        vertical: AppDimens.smMd,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusFull,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── FAQ Section ─────────────────────────────────────────────────────────────

  Widget _buildFaqSection() {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.xl3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: AppDimens.fontXl3,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  children: [TextSpan(text: 'Frequently Asked Question ')],
                ),
              ),
              const SizedBox(height: AppDimens.xs),
              const Text(
                'Quick answers to common questions about booking services.',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimens.xl),
              // Shows first 5 FAQs from assets/common/faq.json
              const FaqAccordion(maxItems: 5),
              const SizedBox(height: AppDimens.lg),
              // TextButton.icon(
              //   onPressed: () => context.push('/help-centre'),
              //   icon: const Icon(Icons.help_outline, size: 18),
              //   label: const Text('View all FAQs in Help Centre'),
              //   style: TextButton.styleFrom(
              //     foregroundColor: AppColors.primary,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Reusable sub-widgets ────────────────────────────────────────────────────

class _ServiceRow extends StatelessWidget {
  final String label;
  final bool muted;

  const _ServiceRow({required this.label, this.muted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.smMd,
      ),
      decoration: BoxDecoration(
        color: muted ? AppColors.surface : Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          if (!muted) ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9), // Bright light blue box
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            ),
            const SizedBox(width: AppDimens.md),
          ],
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: muted ? FontWeight.w500 : FontWeight.w600,
                color: muted ? AppColors.textSecondary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _isHovered ? AppColors.primary : AppColors.surface,
      shape: const CircleBorder(),
      elevation: _isHovered ? 6 : 2,
      shadowColor: _isHovered ? AppColors.primary.withAlpha(80) : null,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (val) => setState(() => _isHovered = val),
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.sm),
          child: Icon(
            widget.icon,
            size: 24,
            color: _isHovered ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
