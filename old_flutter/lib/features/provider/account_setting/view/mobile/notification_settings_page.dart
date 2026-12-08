import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_notification_settings/patch_notification_settings_request.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/notification_setting_tile.dart';

import '../../viewmodel/account_settings_provider_viewmodel.dart';

class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  final _emailNotifications = ValueNotifier<bool>(true);
  final _messageAlerts = ValueNotifier<bool>(true);
  final _pushNotifications = ValueNotifier<bool>(true);
  final _isLoading = ValueNotifier<bool>(false);

  Future<void> _loadSettings() async {
    _isLoading.value = true;
    await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getNotificationSettings()
        .then((data) {
          _emailNotifications.value = data?.emailEnabled ?? true;
          _messageAlerts.value = data?.messageAlertsEnabled ?? true;
          _pushNotifications.value = data?.pushEnabled ?? true;
          _isLoading.value = false;
        });
  }

  Future<void> _updateSettings() async {
    final request = PatchNotificationSettingsRequest(
      emailEnabled: _emailNotifications.value,
      messageAlertsEnabled: _messageAlerts.value,
      pushEnabled: _pushNotifications.value,
    );
    await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .updateNotificationSetting(requestBody: request);
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadSettings());
  }

  @override
  void dispose() {
    _emailNotifications.dispose();
    _messageAlerts.dispose();
    _pushNotifications.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Notification Setting'),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
            vertical: AppDimens.md,
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, isLoading, child) {
              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  // ValueListenableBuilder<bool>(
                  //   valueListenable: _emailNotifications,
                  //   builder: (context, value, _) {
                  //     return NotificationSettingTile(
                  //       icon: Icons.email_outlined,
                  //       title: 'Email Notifications',
                  //       description: 'Receive updates and alerts via email',
                  //       value: value,
                  //       onChanged: (newValue) {
                  //         _emailNotifications.value = newValue;
                  //         _updateSettings();
                  //       },
                  //     );
                  //   },
                  // ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _messageAlerts,
                    builder: (context, value, _) {
                      return NotificationSettingTile(
                        icon: Icons.chat_bubble_outline,
                        title: 'Message Alerts',
                        description:
                            'Get notified when you receive new messages',
                        value: value,
                        onChanged: (newValue) {
                          _messageAlerts.value = newValue;
                          _updateSettings();
                        },
                      );
                    },
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _pushNotifications,
                    builder: (context, value, _) {
                      return NotificationSettingTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'Push Notifications',
                        description:
                            'Get real-time notifications in your browser',
                        value: value,
                        onChanged: (newValue) {
                          _pushNotifications.value = newValue;
                          _updateSettings();
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
