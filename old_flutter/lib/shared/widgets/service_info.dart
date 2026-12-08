import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_brief_info.dart';
import 'package:intl/intl.dart';

import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class ServiceListItemInfo extends StatelessWidget {
  final String status;
  final String title;
  final String? createdAt;
  final String locationText;
  final double budgetPrice;
  final String categoryName;
  final String description;
  final String currency;

  const ServiceListItemInfo({
    required this.status,
    required this.title,
    required this.createdAt,
    required this.locationText,
    required this.budgetPrice,
    required this.categoryName,
    required this.description,
    required this.currency,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);

    final titleText = Text(
      title,
      style: const TextStyle(
        fontSize: AppDimens.fontXl2,
        fontWeight: FontWeight.w600,
      ),
      softWrap: true,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: isMobile
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                spacing: AppDimens.sm,
                children: [
                  // 💡 Flexible is required for horizontal (desktop/web) to constrain width,
                  // but MUST be omitted in vertical (mobile) to avoid unbounded height crash.
                  if (isMobile) titleText else Flexible(child: titleText),
                  Text(
                    (createdAt != null)
                        ? DateFormat(
                            'MMM dd, yyyy',
                          ).format(DateTime.parse(createdAt!))
                        : 'N/A',
                    style: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            buildStatus(status),
          ],
        ),
        TaskBriefInfoRow(
          locationText: locationText,
          budgetPrice: budgetPrice,
          categoryName: categoryName,
          currency: currency,
        ),
        Text(
          description,
          softWrap: true,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
