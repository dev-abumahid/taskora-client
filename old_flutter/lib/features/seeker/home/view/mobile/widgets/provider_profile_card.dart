import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../favorites/viewmodel/favorite_provider_viewmodel.dart';
import '../../../model/provider_model.dart';
import '../../../viewmodel/popular_providers_provider.dart';
import 'favorite_icon.dart';
import 'info_matrix.dart';

class ProviderProfileCard extends ConsumerStatefulWidget {
  const ProviderProfileCard({super.key, required this.profile, this.onTap});

  final ProviderModel profile;
  final VoidCallback? onTap;

  @override
  ConsumerState<ProviderProfileCard> createState() =>
      _ProviderProfileCardState();
}

class _ProviderProfileCardState extends ConsumerState<ProviderProfileCard> {
  bool isBookmarked = false;

  @override
  void initState() {
    super.initState();

    isBookmarked = widget.profile.isFavourite;
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(favoritesProvider);

    return Stack(
      children: [
        Container(
          width: 250,
          decoration: BoxDecoration(
            color: AppColors.background,
            boxShadow: [AppColors.cardShadow],
            borderRadius: BorderRadius.circular(8),
          ),

          margin: EdgeInsets.only(right: 12),
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 20),
                ClipOval(
                  child: Image.network(
                    widget.profile.avatarUrl ?? '',
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;

                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.broken_image_outlined,
                        size: 70,
                        color: AppColors.textGrey100,
                      );
                    },
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  widget.profile.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontStyle: FontStyle.normal,
                  ),
                ),

                Text(
                  widget.profile.categories.first,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.normal,
                  ),
                ),

                Container(
                  decoration: BoxDecoration(color: AppColors.providerCardBg),
                  margin: EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            flex: 1,
                            child: InfoMatrix(
                              title: 'Location',
                              prefix: SvgPicture.asset(
                                "assets/icons/location_outline_icon.svg",
                                width: 16,
                                height: 16,
                                colorFilter: ColorFilter.mode(
                                  AppColors.textSecondary,
                                  BlendMode.srcIn,
                                ),
                              ),

                              value: widget.profile.state ?? '',
                            ),
                          ),

                          Expanded(
                            flex: 1,
                            child: InfoMatrix(
                              title: 'Rate',
                              value:
                                  widget.profile.ratePerHourWeekday == null ||
                                      widget.profile.ratePerHourWeekday == 0
                                  ? "N/A"
                                  : '\$${widget.profile.ratePerHourWeekday} / hr',
                            ),
                          ),

                          Expanded(
                            flex: 1,
                            child: InfoMatrix(
                              title: 'Job Success',
                              value: '${widget.profile.avgRating}%',
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10),

                      PrimaryButton(
                        label: 'View Profile',
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                        height: AppDimens.buttonHeight + AppDimens.xs,
                        onPressed: () => context.push(
                          '${RouteNames.seekerHome}/provider/${widget.profile.id}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        Positioned(
          right: 20,
          top: 30,
          child: watch.when(
            data: (bool data) {
              return FavoriteIcon(
                isBookmarked: isBookmarked,
                onTap: () {
                  final notifier = ref.read(favoritesProvider.notifier);

                  if (isBookmarked) {
                    notifier.removeFavorite(widget.profile.id);
                  } else {
                    notifier.addFavorite(widget.profile.id);
                  }

                  setState(() => isBookmarked = !isBookmarked);

                  ref.invalidate(popularProvidersProvider);
                },
              );
            },
            error: (error, stackTrace) => SizedBox.shrink(),
            loading: () => SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
