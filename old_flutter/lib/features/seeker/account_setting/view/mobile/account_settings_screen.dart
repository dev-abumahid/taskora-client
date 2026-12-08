import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/mobile/tabs/notification_settings_screen.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../service/services/view/mobile/widgets/custom_tab_item.dart';
import 'tabs/card_settings_screen.dart';
import 'tabs/password_settings_screen.dart';
import 'tabs/profile_settings_screen.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  final _tabs = <Widget>[
    ProfileSettingsScreen(),
    PasswordSettingsScreen(),
    CardSettingsScreen(),
    NotificationSettingsScreen(),
  ];

  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Settings')),
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabBar(),
            Expanded(child: SafeArea(top: false, child: _tabs[_index])),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        spacing: 10,
        children: [
          CustomTabItem(
            text: 'Profile',
            isSelected: _index == 0,
            onTap: () => _onChangeTab(0),
          ),
          CustomTabItem(
            text: 'Password',
            isSelected: _index == 1,
            onTap: () => _onChangeTab(1),
          ),
          CustomTabItem(
            text: 'Card',
            isSelected: _index == 2,
            onTap: () => _onChangeTab(2),
          ),
          CustomTabItem(
            text: 'Notifications',
            isSelected: _index == 3,
            onTap: () => _onChangeTab(3),
          ),
        ],
      ),
    );
  }

  void _onChangeTab(int index) {
    setState(() => _index = index);
  }
}
