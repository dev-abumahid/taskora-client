import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_response_data.dart';

class CustomStepper extends StatelessWidget {
  final List<GetServiceDetailStatusRail> steps;

  const CustomStepper({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double calculatedWidth = constraints.maxWidth.clamp(
          450.0,
          AppConstants.tabletBreakpoint.toDouble(),
        );

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: calculatedWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(steps.length * 2 - 1, (i) {
                final bool isStep = i % 2 == 0;
                final int index = i ~/ 2;
                final bool isCompleted = steps[index].state == 'completed';
                final bool isActive = steps[index].state == 'active';

                if (isStep) {
                  return SizedBox(
                    width: 80,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppDimens.xs,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted
                                ? AppColors.primary
                                : Colors.white,
                            border: Border.all(
                              color: (isCompleted || isActive)
                                  ? AppColors.primary
                                  : Colors.grey.shade400,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  )
                                : Text(
                                    "${index + 1}",
                                    style: TextStyle(
                                      fontSize: AppDimens.fontSm,
                                      fontWeight: FontWeight.bold,
                                      color: isActive
                                          ? AppColors.primary
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                          ),
                        ),
                        Text(
                          steps[index].step[0].toUpperCase() +
                              steps[index].step
                                  .substring(1)
                                  .replaceAll('_', ' '),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: (isCompleted || isActive)
                                ? AppColors.primary
                                : Colors.grey.shade600,
                            fontSize: AppDimens.fontMd,
                            fontWeight: (isCompleted || isActive)
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Only the connector lines expand to dynamically handle spacing
                  final bool isLineActive = steps[index].state == 'completed';

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 11),
                      child: Container(
                        height: 2,
                        color: isLineActive
                            ? AppColors.primary
                            : Colors.grey.shade300,
                      ),
                    ),
                  );
                }
              }),
            ),
          ),
        );
      },
    );
  }
}
