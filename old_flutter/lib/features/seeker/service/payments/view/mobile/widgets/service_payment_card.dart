import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../../../app/theme/app_colors.dart';
import '../../../../../../../core/extensions/time_ago.dart';
import '../../../../../../../core/utils/extensions.dart';
import '../../../../../../../shared/constants/payment_status.dart';
import '../../../../../../../shared/widgets/primary_button.dart';
import '../../../../../../../shared/widgets/task_brief_info.dart';
import '../../../../../../payment/model/get_payment_services/get_payment_services_response_data.dart';
import '../../../../services/view/mobile/widgets/status_chip.dart';

class ServicePaymentCard extends StatelessWidget {
  const ServicePaymentCard({
    super.key,
    required this.item,
    this.onTap,
    this.onPay,
    this.isPayLoading = false,
  });

  final ServicePaymentInfoItem item;
  final VoidCallback? onTap;
  final VoidCallback? onPay;
  final bool isPayLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [AppColors.cardShadow],
      ),
      padding: EdgeInsets.all(10),
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 8,
              children: [
                if (item.paymentStatus != null)
                  StatusChip(
                    text: (item.paymentStatus ?? PaymentStatus.failed)
                        .capitalize
                        .replaceAll('_', ' '),
                    color:
                        AppColors.paymentStatus[item.paymentStatus] ??
                        Colors.grey,
                  ),

                StatusChip(
                  text: item.status.capitalize,
                  color: AppColors.status[item.status]!,
                ),
              ],
            ),

            SizedBox(height: 8),

            Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),

                      SizedBox(width: 10),
                      Text(
                        item.createdAt.timeAgo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 8),
            TaskBriefInfoRow(
              locationText: item.locationText,
              budgetPrice: item.acceptedOfferPrice?.toDouble() ?? 0,
              categoryName: item.category['name'] ?? '',
              currency: item.currency,
            ),

            SizedBox(height: 8),

            if (item.paymentStatus == PaymentStatus.pending)
              Divider(color: AppColors.divider),

            SizedBox(height: 8),

            if (item.paymentStatus == PaymentStatus.pending)
              PrimaryButton(
                label: 'Pay Now',
                isLoading: isPayLoading,
                onPressed: onPay ?? () {},
              ),

            if (item.paymentStatus == PaymentStatus.succeeded &&
                item.invoiceUrl != null)
              PrimaryButton(
                width: double.infinity,
                height: 44,
                label: "View Receipt",
                onPressed: () async {
                  if (item.invoiceUrl != null) {
                    await launchUrl(Uri.parse(item.invoiceUrl!));
                  }
                },
                isOutlined: true,
                borderSide: const BorderSide(
                  color: AppColors.cardBorder,
                  width: 1,
                ),
                textColor: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
