import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class MessageStatus extends StatelessWidget {
  final String status;
  const MessageStatus({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color iconColor;
    switch (status.toLowerCase()) {
      case 'seen':
        iconData = Icons.done_all;
        iconColor = Colors.blue;
        break;
      case 'delivered':
        iconData = Icons.done_all;
        iconColor = AppColors.textHint;
        break;
      case 'sent':
        iconData = Icons.done;
        iconColor = AppColors.textHint;
        break;
      default:
        iconData = Icons.access_time;
        iconColor = AppColors.textHint;
    }
    return Icon(iconData, size: AppDimens.iconSm, color: iconColor);
  }
}
