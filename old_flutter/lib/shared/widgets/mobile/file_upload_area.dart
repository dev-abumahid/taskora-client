import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class FileUploadArea extends StatelessWidget {
  final String? fileName;
  final VoidCallback? onTap;

  const FileUploadArea({super.key, this.fileName, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedRectPainter(
          color: AppColors.textSecondary.withOpacity(0.5),
          strokeWidth: 1.5,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimens.xl),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.cloud_upload_outlined,
                size: 48,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimens.md),
              if (fileName != null)
                Text(
                  fileName!,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                )
              else
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontMd,
                    ),
                    children: [
                      TextSpan(text: 'Drag your file(s) or '),
                      TextSpan(
                        text: 'browse',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppDimens.xs),
              const Text(
                'Max 10 MB files are allowed',
                style: TextStyle(
                  color: AppColors.textHint,
                  fontSize: AppDimens.fontSm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  _DashedRectPainter({
    this.color = Colors.black,
    this.strokeWidth = 1.0,
    this.gap = 5.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    Path path = Path();
    path.addRRect(
      RRect.fromLTRBR(
        0,
        0,
        size.width,
        size.height,
        const Radius.circular(AppDimens.radiusLg),
      ),
    );

    Path dashPath = Path();

    double dashWidth = 5.0;
    double dashSpace = 3.0;
    double distance = 0.0;

    for (var segment in path.computeMetrics()) {
      while (distance < segment.length) {
        dashPath.addPath(
          segment.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
