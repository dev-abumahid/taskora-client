import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/send_otp/send_otp_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/verify_otp/verify_otp_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showVerifyOtpDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512),
        child: const VerifyOtpDialog(),
      ),
    ),
  );
}

class VerifyOtpDialog extends ConsumerStatefulWidget {
  const VerifyOtpDialog({super.key});

  @override
  ConsumerState<VerifyOtpDialog> createState() => _VerifyOtpDialogState();
}

class _VerifyOtpDialogState extends ConsumerState<VerifyOtpDialog> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  int _secondsRemaining = 120;
  bool _canResend = false;

  String? _errorMessage;
  bool _isOtpComplete = false;

  // 🟢 Track loading and delivery state states
  bool _isInitialLoading = true;
  bool _isOtpSent = false;
  bool _isResending = false;

  bool phoneIsVerified = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendInitialOtp());
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _secondsRemaining = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        setState(() {
          _canResend = true;
          _timer?.cancel();
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  String _formatTime(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _checkOtpCompletion() {
    setState(() {
      _isOtpComplete = _controllers.every((c) => c.text.isNotEmpty);
      if (_isOtpComplete) _errorMessage = null;
    });
  }

  Future<void> _sendInitialOtp() async {
    try {
      setState(() {
        _errorMessage = null;
        _isOtpSent = false;
        _isInitialLoading = true;
      });

      final res = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .sendOTP(request: SendOtpRequest());

      if (res != null && mounted) {
        if (res.statusCode == 200 || res.statusCode == 201) {
          _startCountdown();
          setState(() {
            _isOtpSent = true;
            _isInitialLoading = false;
            _errorMessage = res.data.message;
          });
        } else {
          setState(() {
            _isOtpSent = false;
            _isInitialLoading = false;
            _errorMessage = res.message;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isOtpSent = false;
          _isInitialLoading = false;
          final data = (e as dynamic).response?.data;
          _errorMessage = (data is Map<String, dynamic>)
              ? data['message']?.toString()
              : (e as dynamic).message?.toString() ??
                    e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  void _handleResendCode() async {
    if (!_canResend || _isResending) return;

    setState(() {
      _errorMessage = null;
      _isResending = true;
    });

    try {
      final res = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .sendOTP(request: SendOtpRequest());

      if (res != null && mounted) {
        if (res.statusCode == 200 || res.statusCode == 201) {
          _startCountdown();
          setState(() {
            _isOtpSent = true;
            _errorMessage = res.data.message;
          });
        } else {
          setState(() => _errorMessage = res.message);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          final data = (e as dynamic).response?.data;
          _errorMessage = (data is Map<String, dynamic>)
              ? data['message']?.toString()
              : (e as dynamic).message?.toString() ??
                    e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _handleVerifyOtp() async {
    final otpCode = _controllers.map((c) => c.text).join();

    if (otpCode.length < 6) {
      setState(() => _errorMessage = "Please enter the full 6-digit code.");
      return;
    }

    setState(() => _errorMessage = null);

    try {
      final res = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .verifyOTP(request: VerifyOtpRequest(code: otpCode));

      if (res != null && mounted) {
        if (res.statusCode == 200 || res.statusCode == 201) {
          if (res.phoneVerified) {
            await ref
                .read(accountSettingsViewModelProvider.notifier)
                .getProfile();
            phoneIsVerified = true;
            Navigator.of(context).pop(phoneIsVerified);
          } else {
            _errorMessage = res.message;
          }
        } else {
          setState(() => _errorMessage = res.message);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          final data = (e as dynamic).response?.data;
          _errorMessage = (data is Map<String, dynamic>)
              ? data['message']?.toString()
              : (e as dynamic).message?.toString() ??
                    e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountSettingsState = ref.watch(accountSettingsViewModelProvider);
    final bool isLoading = accountSettingsState.isLoading;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DialogHeader(
            title: "Enter OTP",
            subtitle: "We have sent a code to your number",
            showClose: true,
            showSubtitle: true,
          ),
          const SizedBox(height: AppDimens.md),

          // ─── STAGE 1: Full Block Initial Loader ────────────────────────────
          if (_isInitialLoading) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppDimens.xl),
              child: Column(
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: AppDimens.md),
                  Text(
                    'Generating verification code...',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ]
          // ─── STAGE 2: Loaded Content Panel ───────────────────────────────
          else ...[
            Text(
              _isOtpSent
                  ? 'Enter OTP'
                  : 'Failed to initialize security challenge.',
              style: TextStyle(
                fontSize: _isOtpSent ? AppDimens.fontLg : AppDimens.fontMd,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimens.xl),

            if (_isOtpSent) ...[
              // ─── 6 OTP TextFields Row ──────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: index == 0 || index == 5 ? 2 : 3,
                      ),
                      child: SizedBox(
                        height: 54,
                        child: CallbackShortcuts(
                          bindings: <ShortcutActivator, VoidCallback>{
                            const SingleActivator(
                              LogicalKeyboardKey.backspace,
                            ): () {
                              if (_controllers[index].text.isEmpty &&
                                  index > 0) {
                                _controllers[index - 1].clear();
                                FocusScope.of(
                                  context,
                                ).requestFocus(_focusNodes[index - 1]);
                              } else {
                                _controllers[index].clear();
                              }
                              _checkOtpCompletion();
                            },
                          },
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            maxLength: 1,
                            enabled: !isLoading,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: AppDimens.fontXl,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              counterText: "",
                              contentPadding: EdgeInsets.zero,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusMd,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.divider,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusMd,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 2,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                if (index < 5) {
                                  FocusScope.of(
                                    context,
                                  ).requestFocus(_focusNodes[index + 1]);
                                } else {
                                  _focusNodes[index].unfocus();
                                }
                              }
                              _checkOtpCompletion();
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],

            // ─── Error Notification Section ──────────────────────────────────
            if (_errorMessage != null) ...[
              const SizedBox(height: AppDimens.md),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: _isOtpSent ? AppColors.error : AppColors.textPrimary,
                  fontSize: AppDimens.fontSm,
                ),
              ),
            ],

            const SizedBox(height: AppDimens.xl),
            if (_isOtpSent) ...[
              PrimaryButton(
                onPressed: (isLoading || !_isOtpComplete)
                    ? () {}
                    : _handleVerifyOtp,
                isLoading: isLoading,
                label: 'Verify',
                width: double.infinity,
                height: 40,
              ),
              const SizedBox(height: AppDimens.xl),
            ],
            // ─── Countdown and Resend Row ────────────────────────────────────
            if (_isOtpSent) ...[
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: AppDimens.md,
                children: [
                  Text(
                    'Didn\'t receive a code?',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary.withAlpha(120),
                    ),
                  ),
                  (_canResend)
                      ? PrimaryButton(
                          label: 'Resend',
                          isOutlined: true,
                          isLoading: _isResending,
                          width: 120,
                          height: 38,
                          textColor: AppColors.primary,
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                          ),
                          onPressed: (!isLoading && !_isResending)
                              ? _handleResendCode
                              : () {},
                        )
                      : Text(
                          "Resend in ${_formatTime(_secondsRemaining)}",
                          style: const TextStyle(
                            fontSize: AppDimens.fontSm,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                          ),
                        ),
                ],
              ),
            ],

            const SizedBox(height: AppDimens.lg),

            // ─── Action Submission Buttons ───────────────────────────────────
            if (!_isOtpSent)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => Navigator.of(context).pop(phoneIsVerified),
                    child: Text(_isOtpSent ? 'Cancel' : 'Close'),
                  ),
                  const SizedBox(width: AppDimens.md),

                  PrimaryButton(
                    label: 'Retry Request',
                    isLoading: isLoading,
                    width: 150,
                    height: 40,
                    color: AppColors.primary,
                    onPressed: _sendInitialOtp,
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
