import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/device_security_service.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

/// Blocks Android hardware back navigation while the security restriction
/// overlay is active so users cannot dismiss or navigate behind it.
class SecurityBackButtonDispatcher extends RootBackButtonDispatcher {
  bool isBlocked = false;

  @override
  Future<bool> didPopRoute() {
    if (isBlocked) {
      return Future<bool>.value(true);
    }
    return super.didPopRoute();
  }
}

/// Guards the mobile app in release mode by checking Developer Mode and
/// USB Debugging on startup and every time the app resumes from background.
class DeveloperSecurityGate extends StatefulWidget {
  final Widget child;
  final DeviceSecurityService? securityService;
  final ValueChanged<bool>? onRestrictionChanged;

  const DeveloperSecurityGate({
    super.key,
    required this.child,
    this.securityService,
    this.onRestrictionChanged,
  });

  @override
  State<DeveloperSecurityGate> createState() => _DeveloperSecurityGateState();
}

class _DeveloperSecurityGateState extends State<DeveloperSecurityGate>
    with WidgetsBindingObserver {
  late final DeviceSecurityService _securityService;
  DeviceSecurityStatus _status = DeviceSecurityStatus.safe;
  bool _isChecking = false;
  bool _isOpeningSettings = false;

  @override
  void initState() {
    super.initState();
    _securityService = widget.securityService ?? DeviceSecurityService();
    WidgetsBinding.instance.addObserver(this);
    _checkDeviceSecurity();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkDeviceSecurity();
    }
  }

  Future<void> _checkDeviceSecurity() async {
    if (!_securityService.isEnforced || _isChecking) return;

    _isChecking = true;
    try {
      final status = await _securityService.checkStatus();
      if (!mounted) return;
      if (_status != status) {
        setState(() => _status = status);
        widget.onRestrictionChanged?.call(status.isRestricted);
      }
    } finally {
      _isChecking = false;
    }
  }

  Future<void> _handleOpenDeveloperSettings() async {
    if (_isOpeningSettings) return;
    setState(() => _isOpeningSettings = true);
    try {
      await _securityService.openDeveloperSettings();
    } finally {
      if (mounted) {
        setState(() => _isOpeningSettings = false);
      }
    }
  }

  Future<void> _handleCancel() async {
    await _securityService.exitApp();
  }

  @override
  Widget build(BuildContext context) {
    final isBlocked = _status.isRestricted;

    return Stack(
      children: [
        ExcludeSemantics(
          excluding: isBlocked,
          child: AbsorbPointer(
            absorbing: isBlocked,
            child: widget.child,
          ),
        ),
        if (isBlocked) ...[
          const ModalBarrier(
            dismissible: false,
            color: Color(0x8A000000),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.screenHPadding,
                  vertical: AppDimens.lg,
                ),
                child: DeveloperModeBlockDialog(
                  status: _status,
                  isOpeningSettings: _isOpeningSettings,
                  onOpenSettings: _handleOpenDeveloperSettings,
                  onCancel: _handleCancel,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Non-dismissible security dialog shown when the device is rooted or when
/// Developer Mode / USB Debugging is enabled in a release build.
class DeveloperModeBlockDialog extends StatelessWidget {
  final DeviceSecurityStatus status;
  final bool isOpeningSettings;
  final VoidCallback onOpenSettings;
  final VoidCallback onCancel;

  const DeveloperModeBlockDialog({
    super.key,
    required this.status,
    required this.onOpenSettings,
    required this.onCancel,
    this.isOpeningSettings = false,
  });

  String _descriptionText() {
    if (status.isRooted) {
      return 'For your account and payment safety, Taskora cannot be used on a rooted device.';
    }
    if (status.developerModeEnabled && status.usbDebuggingEnabled) {
      return 'For your account and payment safety, Taskora cannot be used while Developer Mode and USB Debugging is turned on.';
    }
    if (status.usbDebuggingEnabled) {
      return 'For your account and payment safety, Taskora cannot be used while USB Debugging is turned on.';
    }
    return 'For your account and payment safety, Taskora cannot be used while Developer Mode is turned on.';
  }

  List<String> _activeIssues() {
    return [
      if (status.isRooted) 'Root access detected',
      if (status.developerModeEnabled) 'Developer Mode is enabled',
      if (status.usbDebuggingEnabled) 'USB Debugging is enabled',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final activeIssues = _activeIssues();
    final isRooted = status.isRooted;

    return Material(
      color: AppColors.surface,
      elevation: 12,
      borderRadius: BorderRadius.circular(AppDimens.radiusXl),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppDimens.xl4,
                height: AppDimens.xl4,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.security_rounded,
                  color: AppColors.error,
                  size: AppDimens.iconXl,
                ),
              ),
              const SizedBox(height: AppDimens.mdLg),
              Text(
                'Security Notice',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: AppDimens.fontXl,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.sm),
              Text(
                _descriptionText(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: AppDimens.fontMd,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimens.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.smMd),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < activeIssues.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppDimens.xs),
                      _StatusRow(label: activeIssues[i]),
                    ],
                    const SizedBox(height: AppDimens.sm),
                    Text(
                      isRooted
                          ? 'Rooted devices are not supported for security reasons.'
                          : 'Turn off Developer options in your phone settings, then return to the app to continue.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: AppDimens.fontSm,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.lg),
              if (isRooted)
                PrimaryButton(
                  label: 'Exit App',
                  prefixIcon: Icons.exit_to_app_rounded,
                  fontSize: AppDimens.fontMd,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.smMd,
                  ),
                  onPressed: onCancel,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                )
              else ...[
                PrimaryButton(
                  label: 'Open Settings',
                  prefixIcon: Icons.settings_outlined,
                  fontSize: AppDimens.fontMd,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.smMd,
                  ),
                  isLoading: isOpeningSettings,
                  onPressed: onOpenSettings,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                ),
                const SizedBox(height: AppDimens.smMd),
                SizedBox(
                  width: double.infinity,
                  height: AppDimens.buttonHeight,
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: AppDimens.fontMdLg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;

  const _StatusRow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          color: AppColors.warning,
          size: AppDimens.iconSm,
        ),
        const SizedBox(width: AppDimens.sm),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: AppDimens.fontSmMd,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
