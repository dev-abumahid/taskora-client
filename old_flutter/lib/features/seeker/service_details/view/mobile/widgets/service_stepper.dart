import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../core/utils/extensions.dart';

class ServiceStepper extends StatelessWidget {
  ServiceStepper({super.key, this.currentStep = 'selected'});

  final String currentStep;

  final List<String> _steps = [
    'posted',
    'bidding',
    'selected',
    'in_progress',
    'completed',
  ];

  /// Returns a list of indexes that are considered "active" (completed or current)
  /// based on the provided [currentStep].
  List<int> getActiveIndexes(String currentStep) {
    final index = _steps.indexOf(currentStep);
    if (index == -1) return [];
    // Steps from 0 up to and including the current step are active
    return List<int>.generate(index + 1, (i) => i);
  }

  @override
  Widget build(BuildContext context) {
    final activeIndexes = getActiveIndexes(currentStep);
    final currentIndex = _steps.indexOf(currentStep);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: List.generate(_steps.length, (index) {
          final step = _steps[index].replaceAll('_', ' ').capitalize;
          final isActive = activeIndexes.contains(index);

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive
                            ? AppColors.primary
                            : AppColors.textGrey100,
                      ),
                      color: isActive ? AppColors.primary : null,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: isActive
                        ? _buildCheckIcon(isActive: isActive)
                        : _buildCenterText(index),
                  ),
                  Text(
                    step,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: isActive
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                ],
              ),
              if (index != _steps.length - 1)
                _buildHorizontalBar(isActive: index <= currentIndex),
            ],
          );
        }),
      ),
    );
  }

  Text _buildCenterText(int index) {
    return Text(
      '0${index + 1}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.inter(
        fontWeight: FontWeight.w400,
        fontSize: 10,
        color: AppColors.textPrimary,
        fontStyle: FontStyle.normal,
      ),
    );
  }

  Container _buildHorizontalBar({required bool isActive}) {
    return Container(
      height: 2,
      width: 40,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.textGrey100,
      ),
    );
  }

  Widget _buildCheckIcon({required bool isActive}) {
    return Icon(
      Icons.check,
      color: isActive ? AppColors.textWhite : AppColors.textGrey100,
      size: 16,
    );
  }
}
