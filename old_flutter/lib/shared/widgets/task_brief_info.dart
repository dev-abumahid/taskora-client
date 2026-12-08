import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class TaskBriefInfoRow extends StatelessWidget {
  final String locationText;
  final double budgetPrice;
  final String categoryName;
  final String currency;

  const TaskBriefInfoRow({
    super.key,
    required this.locationText,
    required this.budgetPrice,
    required this.categoryName,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          spacing: AppDimens.md,
          children: [
            Row(
              spacing: AppDimens.smMd,
              children: [
                const ReusableSvgImage(
                  assetPath: "assets/icons/location_outline_icon.svg",
                  width: AppDimens.iconMd,
                  height: AppDimens.iconMd,
                  color: Color(0xFF717272),
                ),
                Text(
                  locationText,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF717272),
                  ),
                ),
              ],
            ),

            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Color(0xFFD9D9D9),
            ),

            // Budget Section
            Text(
              currencyFormat(currency, budgetPrice),
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
                color: Color(0xFF717272),
              ),
            ),

            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Color(0xFFD9D9D9),
            ),

            // Category Section
            Text(
              categoryName,
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
