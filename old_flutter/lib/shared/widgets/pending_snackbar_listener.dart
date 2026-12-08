import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';

/// Listens to [pendingSnackbarProvider] and shows a floating snackbar when a
/// message is set (e.g. logout success, auth-guard role mismatch).
class PendingSnackbarListener extends ConsumerStatefulWidget {
  final Widget child;

  const PendingSnackbarListener({super.key, required this.child});

  @override
  ConsumerState<PendingSnackbarListener> createState() =>
      _PendingSnackbarListenerState();
}

class _PendingSnackbarListenerState
    extends ConsumerState<PendingSnackbarListener> {
  @override
  void initState() {
    super.initState();
    // Handle messages set before this widget mounted (e.g. router redirect).
    WidgetsBinding.instance.addPostFrameCallback((_) => _showIfPending());
  }

  void _showSnackBar(PendingSnackbarMessage snackbar) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(snackbar.message),
        backgroundColor: snackbar.isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: snackbar.isError ? 4 : 3),
      ),
    );
  }

  void _showIfPending() {
    if (!mounted) return;
    final snackbar = ref.read(pendingSnackbarProvider);
    if (snackbar != null) {
      ref.read(pendingSnackbarProvider.notifier).clear();
      _showSnackBar(snackbar);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PendingSnackbarMessage?>(pendingSnackbarProvider, (_, snackbar) {
      if (snackbar != null) {
        ref.read(pendingSnackbarProvider.notifier).clear();
        _showSnackBar(snackbar);
      }
    });
    return widget.child;
  }
}
