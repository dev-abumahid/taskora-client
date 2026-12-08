import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_notification_settings/get_notification_settings_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/form_box.dart';

import '../../../../../provider/account_setting/viewmodel/account_settings_provider_viewmodel.dart';

class NotificationTabView extends ConsumerStatefulWidget {
  const NotificationTabView({super.key});

  @override
  ConsumerState<NotificationTabView> createState() =>
      _NotificationTabViewState();
}

class _NotificationTabViewState extends ConsumerState<NotificationTabView> {
  GetNotificationSettingsResponseData? _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final result = await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getNotificationSettings();
    if (mounted && result != null) {
      setState(() {
        _settings = result;
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _updateSetting(String key, bool value) async {
    final request = PatchNotificationSettingsRequest(
      emailEnabled: key == 'email' ? value : _settings?.emailEnabled,
      pushEnabled: key == 'push' ? value : _settings?.pushEnabled,
      messageAlertsEnabled: key == 'message'
          ? value
          : _settings?.messageAlertsEnabled,
    );
    await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .updateNotificationSetting(requestBody: request);
    await _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppDimens.xl),
      child: Align(
        alignment: Alignment.topLeft,
        child: FormBox(
          title: "Notification Preferences",
          child: Column(
            children: [
              Column(
                spacing: AppDimens.md,
                children: [
                  // _buildNotificationSettingsItem(
                  //   icon: Icons.email_outlined,
                  //   title: "Email Notifications",
                  //   subtitle: "Receive updates and alerts via email",
                  //   value: _settings?.emailEnabled ?? false,
                  //   onChanged: (val) => _updateSetting('email', val),
                  // ),
                  _buildNotificationSettingsItem(
                    icon: Icons.notifications_none,
                    title: "Push Notifications",
                    subtitle: "Get real-time notifications in your browser",
                    value: _settings?.pushEnabled ?? false,
                    onChanged: (val) => _updateSetting('push', val),
                  ),
                  _buildNotificationSettingsItem(
                    icon: Icons.chat_bubble_outline,
                    title: "Message Alerts",
                    subtitle: "Get notified when you receive new messages",
                    value: _settings?.messageAlertsEnabled ?? false,
                    onChanged: (val) => _updateSetting('message', val),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationSettingsItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimens.sm),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimens.fontMd,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontSm,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
