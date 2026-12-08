import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_reviews/provider_review.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/view/web/dialog/book_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/viewmodel/provider_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/viewmodel/provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';

class ProviderDetailsPage extends ConsumerStatefulWidget {
  final String providerId;
  const ProviderDetailsPage({super.key, required this.providerId});

  @override
  ConsumerState<ProviderDetailsPage> createState() =>
      _ProviderDetailsPageState();
}

class _ProviderDetailsPageState extends ConsumerState<ProviderDetailsPage> {
  final ValueNotifier<List<ProviderReview>> _reviewsNotifier = ValueNotifier(
    [],
  );
  final ValueNotifier<bool> _reviewsLoadingNotifier = ValueNotifier(true);
  final ValueNotifier<String?> _reviewsErrorNotifier = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _reviewsNotifier.dispose();
    _reviewsLoadingNotifier.dispose();
    _reviewsErrorNotifier.dispose();
    super.dispose();
  }

  Future<void> _loadReviews({int page = 1}) async {
    _reviewsLoadingNotifier.value = true;
    _reviewsErrorNotifier.value = null;
    try {
      final reviews = await ref
          .read(providerRepositoryProvider)
          .getProviderReviews(providerId: widget.providerId, page: page);
      _reviewsNotifier.value = reviews;
    } catch (e) {
      _reviewsErrorNotifier.value = e.toString();
    } finally {
      _reviewsLoadingNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final providerAsync = ref.watch(providerDetailProvider(widget.providerId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: "Provider Details"),
      body: SafeArea(
        child: providerAsync.when(
          data: (response) {
            final provider = response?.data;
            if (provider == null) {
              return const Center(child: Text("Provider not found"));
            }
            return _buildContent(provider);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text("Error: $err")),
        ),
      ),
    );
  }

  Widget _buildContent(GetProviderDetailResponseData provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.mdLg,
        vertical: AppDimens.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ProfilePic(
              imageUrl: provider.avatarUrlString,
              placeholder: provider.name,
              imageCircular: true,
              width: 100,
              height: 100,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  provider.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: AppDimens.fontXl2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: Text(
                  provider.avgRating?.toStringAsFixed(1) ?? "0",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          _buildInfoGrid(provider),
          // const SizedBox(height: AppDimens.lg),
          // _buildContactInfo(provider),
          const SizedBox(height: AppDimens.lg),
          PrimaryButton(
            label: "Book Now",
            height: 40,
            onPressed: () {
              showBookProviderDialog(context, providerId: provider.id);
            },
          ),
          const SizedBox(height: AppDimens.lg),
          _ExpandableSection(
            title: "About",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.description,
                  textAlign: .start,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontMd,
                    height: 1.5,
                  ),
                ),
                // const SizedBox(height: AppDimens.md),
                // DetailsPhotosGallery(
                //     imageUrls: provider.
                // ),
              ],
            ),
          ),
          _ExpandableSection(
            title: "Rates",
            child: _buildRatesSection(provider),
          ),
          _ExpandableSection(
            title: "Skills",
            child: Wrap(
              spacing: AppDimens.sm,
              runSpacing: AppDimens.sm,
              children: provider.skills.isEmpty
                  ? [
                      const Text(
                        "No skills listed",
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ]
                  : provider.skills
                        .map((skill) => _SkillTag(label: skill))
                        .toList(),
            ),
          ),
          _ExpandableSection(
            title: "Employees",
            child: Column(
              children: provider.employees.isEmpty
                  ? [
                      const Text(
                        "No employees listed",
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ]
                  : provider.employees
                        .map((e) => _EmployeeCard(employee: e))
                        .toList(),
            ),
          ),
          _ExpandableSection(title: "Reviews", child: _buildReviewsSection()),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(GetProviderDetailResponseData provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _IconLabel(
                label: provider.categories.join(', '),
                icon: const Icon(
                  Icons.work_outline,
                  size: 18,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.sm),
        Row(
          children: [
            Expanded(
              child: _IconLabel(
                label: provider.isCertified ? "Certified" : "Not Certified",
                icon: ReusableSvgImage(
                  assetPath: provider.isCertified
                      ? "assets/icons/certified.svg"
                      : "assets/icons/uncertified.svg",
                  width: 18,
                  height: 18,
                ),
              ),
            ),
            Expanded(
              child: _IconLabel(
                label:
                    "ID & Police ${(provider.isVerified) ? "Verified" : "Not Verified"}",
                icon: Image.asset(
                  provider.isVerified
                      ? "assets/images/police_check.png"
                      : "assets/images/police_uncheck.png",
                  width: 18,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.verified_user,
                    size: 18,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.sm),
        Row(
          children: [
            Expanded(
              child: _IconLabel(
                label: provider.countryString,
                icon: Image.asset(
                  "assets/images/country.png",
                  width: 18,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.flag, size: 18),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactInfo(GetProviderDetailResponseData provider) {
    return Column(
      children: [
        _ContactRow(label: "Email:", value: provider.email),
        const SizedBox(height: AppDimens.xs),
        _ContactRow(label: "Mobile:", value: provider.phoneString),
      ],
    );
  }

  Widget _buildRatesSection(GetProviderDetailResponseData provider) {
    String fmt(double? v) => v == null || v == 0
        ? "N/A"
        : '\$${v % 1 == 0 ? v.toInt() : v.toStringAsFixed(0)}';

    return Column(
      children: [
        _RateRow(
          title: "Rate Per Hour",
          items: [
            _RateItem(
              value: fmt(provider.ratePerHourWeekday),
              label: "Weekday",
            ),
            _RateItem(
              value: fmt(provider.ratePerHourWeekend),
              label: "Weekend",
            ),
            _RateItem(
              value: fmt(provider.ratePerHourHoliday),
              label: "Holiday",
            ),
          ],
        ),
        const Divider(height: AppDimens.xl, color: AppColors.divider),
        _RateRow(
          title: "Subscription Rate",
          items: [
            _RateItem(
              value: fmt(provider.subscriptionRate1Month),
              label: "1 Month",
            ),
            _RateItem(
              value: fmt(provider.subscriptionRate3Months),
              label: "3 Months",
            ),
            _RateItem(
              value: fmt(provider.subscriptionRate6Months),
              label: "6 Months",
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    return ValueListenableBuilder<bool>(
      valueListenable: _reviewsLoadingNotifier,
      builder: (context, isLoading, _) {
        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return ValueListenableBuilder<String?>(
          valueListenable: _reviewsErrorNotifier,
          builder: (context, error, _) {
            if (error != null) {
              return const Center(child: Text("Could not load reviews"));
            }
            return ValueListenableBuilder<List<ProviderReview>>(
              valueListenable: _reviewsNotifier,
              builder: (context, reviews, _) {
                if (reviews.isEmpty) {
                  return const Center(child: Text("No reviews yet"));
                }
                return Column(
                  children: reviews.map((r) => _ReviewItem(review: r)).toList(),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ExpandableSection extends StatelessWidget {
  final String title;
  final Widget child;
  final bool? initiallyExpanded;

  const _ExpandableSection({
    required this.title,
    required this.child,
    this.initiallyExpanded,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        expandedAlignment: .centerLeft,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        initiallyExpanded: initiallyExpanded ?? false,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppDimens.lg),
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.primary,
        shape: const Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
        collapsedShape: const Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
        children: [child],
      ),
    );
  }
}

class _IconLabel extends StatelessWidget {
  final String label;
  final Widget icon;

  const _IconLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon,
        const SizedBox(width: AppDimens.xs),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final String label;
  final String value;

  const _ContactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _RateRow extends StatelessWidget {
  final String title;
  final List<_RateItem> items;

  const _RateRow({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimens.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(items.length * 2 - 1, (index) {
            if (index.isOdd) {
              return Container(height: 30, width: 1, color: AppColors.divider);
            }
            return Expanded(child: items[index ~/ 2]);
          }),
        ),
      ],
    );
  }
}

class _RateItem extends StatelessWidget {
  final String value;
  final String label;

  const _RateItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: AppDimens.fontXl,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimens.fontXs,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _SkillTag extends StatelessWidget {
  final String label;
  const _SkillTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: AppDimens.fontMd),
      ),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final ProviderEmployee employee;

  const _EmployeeCard({required this.employee});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.sm),
      padding: const EdgeInsets.all(AppDimens.sm),
      decoration: BoxDecoration(
        color: employee.isOwner ? const Color(0xFFF0F7FF) : Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          ProfilePic(
            imageUrl: employee.avatarUrl,
            placeholder: employee.name,
            width: 50,
            height: 50,
            imageCircular: true,
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      employee.name,
                      style: TextStyle(
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.bold,
                        color: employee.isOwner
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (employee.isOwner) ...[
                      const SizedBox(width: AppDimens.xs),
                      const Icon(
                        Icons.person,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
                Text(
                  employee.designation,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final ProviderReview review;
  const _ReviewItem({required this.review});

  @override
  Widget build(BuildContext context) {
    String? formattedDate;
    if (review.createdAt != null) {
      try {
        formattedDate = DateFormat(
          'MMM dd, yyyy',
        ).format(DateTime.parse(review.createdAt!));
      } catch (_) {}
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProfilePic(
                imageUrl: review.seekerAvatarUrl ?? '',
                placeholder: review.seekerName,
                width: 35,
                height: 35,
                imageCircular: true,
              ),
              const SizedBox(width: AppDimens.sm),
              Text(
                review.seekerName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),
          Row(
            children: [
              Flexible(
                child: Text(
                  review.jobTitle ?? "Service Provider",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.xs),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: Text(
                  review.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              StarRating(rating: review.rating.roundToDouble(), maxStars: 5),
              const Spacer(),
              if (formattedDate != null)
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: AppDimens.sm),
            Text(
              review.comment!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontMd,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
