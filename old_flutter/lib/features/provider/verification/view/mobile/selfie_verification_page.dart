import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/verification_status_notice.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SelfieVerificationPage extends ConsumerStatefulWidget {
  const SelfieVerificationPage({super.key});

  @override
  ConsumerState<SelfieVerificationPage> createState() =>
      _SelfieVerificationPageState();
}

class _SelfieVerificationPageState
    extends ConsumerState<SelfieVerificationPage> {
  final _sessionIsLoading = ValueNotifier<bool>(false);
  final _caseIsLoading = ValueNotifier<bool>(false);
  VerificationCase? _case;

  Future<void> _loadCase() async {
    _caseIsLoading.value = true;
    final result = await ref
        .read(verificationViewModelProvider.notifier)
        .getCase();
    if (mounted) {
      _case = result;
      _caseIsLoading.value = false;
    }
  }

  Future<void> _startVerification() async {
    _sessionIsLoading.value = true;
    try {
      final session = await ref
          .read(verificationViewModelProvider.notifier)
          .createSelfieSession();
      if (!mounted) return;
      await Navigator.of(context, rootNavigator: true)
          .push<bool>(
            MaterialPageRoute(
              builder: (context) =>
                  _SelfieVerificationWidget(sessionUrl: session.sessionUrl),
            ),
          )
          .then((_) {
            _loadCase();
          });
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'An unexpected error occurred';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _sessionIsLoading.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCase();
  }

  @override
  void dispose() {
    _sessionIsLoading.dispose();
    _caseIsLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Verification'),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.screenHPadding,
          vertical: AppDimens.lg,
        ),
        child: ValueListenableBuilder<bool>(
          valueListenable: _caseIsLoading,
          builder: (context, isLoading, child) {
            if (isLoading)
              return const Center(child: CircularProgressIndicator());

            final step = _case?.stepOf('SELFIE');
            final isSubmitted = step?.isSubmitted ?? false;
            final stepStatus = step?.status ?? 'pending';

            String effectiveStatus;
            String title;
            String message;

            if (stepStatus == 'rejected') {
              effectiveStatus = 'rejected';
              title = 'Selfie Verification Failed';
              final reason = step?.rejectionReason;
              final note = step?.rejectionNote;

              message =
                  (reason != null && reason.isNotEmpty) ||
                      (note != null && note.isNotEmpty)
                  ? '${reason != null && reason.isNotEmpty ? '(${reason.toTitleCaseFromSnake}) ' : ''}${note ?? ''}'
                        .trim()
                  : 'We couldn\'t verify your selfie. Please review the details and try again.';
            } else if (stepStatus == 'approved') {
              effectiveStatus = 'approved';
              title = 'Selfie Verified';
              message = 'Your selfie has been successfully verified.';
            } else if (stepStatus == 'submitted') {
              effectiveStatus = 'submitted';
              title = 'Selfie Under Review';
              message = 'Your selfie is currently being reviewed.';
            } else {
              effectiveStatus = 'pending';
              title = 'Selfie Verification';
              message = 'Please complete your selfie verification process.';
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VerificationStatusNotice(
                    title: title,
                    message: message,
                    status: effectiveStatus,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  const Text(
                    'Step 3 : Real time selfie',
                    style: TextStyle(
                      fontSize: AppDimens.fontXl2,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  Center(
                    child: SvgPicture.asset(
                      'assets/icons/mobile/selfie_icon.svg',
                      height: 120,
                      width: 120,
                    ),
                  ),
                  const SizedBox(height: AppDimens.lg),
                  const Text(
                    'Before take your photo, please make sure that',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: AppDimens.fontLg,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  _buildInstructionItem(
                    'Face must be fully visible and centered in the frame',
                  ),
                  _buildInstructionItem('Even, well-lit environment'),
                  _buildInstructionItem('Eyes open, mouth closed'),
                  const SizedBox(height: 40),

                  if (!isSubmitted)
                    ValueListenableBuilder<bool>(
                      valueListenable: _sessionIsLoading,
                      builder: (context, value, child) {
                        return PrimaryButton(
                          label: 'Start Verification',
                          isLoading: value,
                          onPressed: _startVerification,
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Icon(Icons.circle, size: 6, color: AppColors.textSecondary),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelfieVerificationWidget extends StatefulWidget {
  final String sessionUrl;

  const _SelfieVerificationWidget({required this.sessionUrl});

  @override
  State<_SelfieVerificationWidget> createState() =>
      _SelfieVerificationWidgetState();
}

class _SelfieVerificationWidgetState extends State<_SelfieVerificationWidget> {
  late final WebViewController webViewController;
  final isLoading = ValueNotifier<bool>(true);

  Future<bool> requestPermission() async {
    final status = await [Permission.camera, Permission.microphone].request();

    final isCameraGranted = status[Permission.camera]?.isGranted ?? false;
    final isMicrophoneGranted =
        status[Permission.microphone]?.isGranted ?? false;

    if (isCameraGranted && isMicrophoneGranted) return true;

    if (mounted) {
      final isPermanentlyDenied =
          status[Permission.camera]!.isPermanentlyDenied ||
          status[Permission.microphone]!.isPermanentlyDenied;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPermanentlyDenied
                ? 'Camera and Microphone permissions are permanently denied.'
                : 'Camera and Microphone permissions are required for verification.',
          ),
          backgroundColor: AppColors.error,
          action: isPermanentlyDenied
              ? SnackBarAction(
                  label: 'Settings',
                  textColor: Colors.white,
                  onPressed: () => openAppSettings(),
                )
              : null,
        ),
      );
    }
    return false;
  }

  WebViewController getController() {
    // iOS/macOS-specific creation params must be set BEFORE the controller
    // is constructed — they can't be changed afterwards.
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params);

    controller
      ..setBackgroundColor(Colors.white)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => controller.clearCache(),
          onProgress: (value) {
            if (value >= 100) {
              isLoading.value = false;
            }
          },
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            if (request.url != widget.sessionUrl) {
              context.pop();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    // Cross-platform grant — covers Android's WebChromeClient.onPermissionRequest
    // AND iOS's WKUIDelegate.requestMediaCapturePermissionFor under one call.
    controller.platform.setOnPlatformPermissionRequest((
      PlatformWebViewPermissionRequest request,
    ) {
      request.grant();
    });

    // Android-only: allow autoplay/media without a user gesture.
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    }

    return controller;
  }

  Future<void> webViewInitializing() async {
    final granted = await requestPermission();
    if (!granted) {
      if (mounted) context.pop();
      return;
    }
    webViewController = getController();
    await webViewController.loadRequest(Uri.parse(widget.sessionUrl));
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => webViewInitializing());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: isLoading,
          builder: (context, value, child) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              alignment: .center,
              color: Colors.white,
              child: Stack(
                alignment: .center,
                children: [
                  if (!value) WebViewWidget(controller: webViewController),
                  if (value) const CircularProgressIndicator(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
