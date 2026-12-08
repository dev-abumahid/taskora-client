import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';

class PriceRangeSlider extends StatelessWidget {
  final RangeValues values;
  final double min;
  final double max;
  final String currency;
  final ValueChanged<RangeValues> onChanged;
  final String? label;

  const PriceRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 3000,
    this.currency = 'AUD',
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label!,
                style: const TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: AppColors.textBlack),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
        ],
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.primary.withOpacity(0.1),
            thumbColor: Colors.white,
            overlayColor: AppColors.primary.withOpacity(0.1),
            trackHeight: 4,
            rangeThumbShape: const RoundRangeSliderThumbShape(
              enabledThumbRadius: 10,
              elevation: 2,
            ),
          ),
          child: RangeSlider(
            values: values,
            min: min,
            max: max,
            divisions: (max - min).toInt(),
            onChanged: (newValues) {
              onChanged(
                RangeValues(
                  newValues.start.roundToDouble(),
                  newValues.end.roundToDouble(),
                ),
              );
            },
          ),
        ),

        // Dots under slider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              11,
              (index) => Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Color(0xFFD1D5DB),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.md),

        // Min/Max Labels
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Min',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontSmMd,
              ),
            ),
            Text(
              'Max',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontSmMd,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.xs),

        // Values
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              currencyFormat(currency, values.start),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: AppDimens.fontMd,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              currencyFormat(currency, values.end),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: AppDimens.fontMd,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
