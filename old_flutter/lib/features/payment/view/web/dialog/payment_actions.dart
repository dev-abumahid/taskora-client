import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:html' as html;

import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/contract_paper.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

void callPaymentGateway({
  required BuildContext context,
  required String checkoutURL,
  required String jobType,
  required String jobID,
}) {
  final currentPath = GoRouter.of(
    context,
  ).routeInformationProvider.value.location;

  html.window.sessionStorage['return_to'] = currentPath;
  if (jobType == 'single_task') {
    html.window.sessionStorage['post_action'] = 'single_task';
  } else {
    html.window.sessionStorage['post_action'] = 'contract';
  }
  html.window.sessionStorage['job_id'] = jobID;

  print(html.window.sessionStorage);

  html.window.location.href = checkoutURL;
}

class PaymentReturnHandler extends StatefulWidget {
  final String status;
  const PaymentReturnHandler({super.key, required this.status});

  @override
  State<PaymentReturnHandler> createState() => _PaymentReturnHandlerState();
}

class _PaymentReturnHandlerState extends State<PaymentReturnHandler> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final returnTo = html.window.sessionStorage['return_to'] ?? '/';
      final action = html.window.sessionStorage['post_action'];
      final jobId = html.window.sessionStorage['job_id'];

      html.window.sessionStorage.remove('return_to');
      html.window.sessionStorage.remove('post_action');
      html.window.sessionStorage.remove('job_id');

      if (!mounted) return;

      if (widget.status == 'success') {
        context.go(returnTo);
        if (action == 'contract' && jobId != null) {
          // Use a post frame callback to ensure the new route is ready to host a dialog
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              showContractPaperDialog(context, jobId: jobId);
            }
          });
        }
      } else if (action == 'single_task') {
        context.go(RouteNames.seekerPayment);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Checkout failed"),
            backgroundColor: AppColors.error,
          ),
        );
        context.go(returnTo);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
