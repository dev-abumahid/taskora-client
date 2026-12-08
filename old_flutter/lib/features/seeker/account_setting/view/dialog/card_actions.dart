import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:html' as html;
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

void callAddCardGateway({
  required BuildContext context,
  required String addCardURL,
  String? returnToPath,
}) {
  final targetPath = returnToPath ?? RouteNames.cardsSettings;
  html.window.sessionStorage['return_to'] = targetPath;
  html.window.location.href = addCardURL;
}

class AddCardReturnHandler extends ConsumerStatefulWidget {
  final String cardStatus;
  final String? sessionId;
  const AddCardReturnHandler({
    super.key,
    required this.cardStatus,
    this.sessionId,
  });

  @override
  ConsumerState<AddCardReturnHandler> createState() =>
      _AddCardReturnHandlerState();
}

class _AddCardReturnHandlerState extends ConsumerState<AddCardReturnHandler> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final returnTo =
          html.window.sessionStorage['return_to'] ?? RouteNames.cardsSettings;
      html.window.sessionStorage.remove('return_to');

      if (!mounted) return;

      if (widget.cardStatus == 'added') {
        // Small delay to allow backend to finish processing the Stripe webhook
        await Future.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Card has been added successfully!")),
        );
      } else if (widget.cardStatus == 'cancelled') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Card processing has been cancelled."),
            backgroundColor: AppColors.error,
          ),
        );
      }

      // Clean the browser URL bar from "/cards?added=true&session_id=..."
      // to the proper hash URL "/#/settings/cards"
      try {
        html.window.history.replaceState(null, '', '/#$returnTo');
      } catch (_) {}

      context.go(returnTo);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              "Finalizing your card details...",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
