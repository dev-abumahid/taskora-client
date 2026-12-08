import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AddCardWebView extends ConsumerStatefulWidget {
  final String url;

  const AddCardWebView({super.key, required this.url});

  @override
  ConsumerState<AddCardWebView> createState() => _AddCardWebViewState();
}

class _AddCardWebViewState extends ConsumerState<AddCardWebView> {
  WebViewController controller = WebViewController();

  @override
  void initState() {
    super.initState();

    _initWebViewController();
  }

  void _initWebViewController() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onUrlChange: _onUrlChange,
          onPageStarted: _onPageStarted,
          onPageFinished: _onPageFinished,
          // onNavigationRequest: _onNavigationRequest,
          onWebResourceError: (WebResourceError error) {},
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Stripe Checkout'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(false),
        ),
      ),
      body: SafeArea(child: WebViewWidget(controller: controller)),
    );
  }

  void _onUrlChange(UrlChange change) {
    log('$runtimeType:: @onUrlChange => ${change.url}');

    if (change.url!.contains('added=true')) {
      // ref.read(accountSettingsViewModelProvider.notifier).getCardsList();
      context.pop(true);
    }

    if (change.url!.contains('cancelled=true')) {
      // ref.read(accountSettingsViewModelProvider.notifier).getCardsList();
      context.pop(true);
    }

    if (change.url!.contains('/checkout/success')) {
      context.pop(true);
    }

    if (change.url!.contains('/checkout/cancel')) {
      context.pop(false);
    }
  }

  void _onPageStarted(String url) {
    log('$runtimeType:: @onPageStarted => $url');

    if (url.contains('/payment/success')) {}

    if (url.contains('/payment/failed')) {}
  }

  void _onPageFinished(String url) {
    log('$runtimeType:: @onPageFinished => $url');
  }

  /* FutureOr<NavigationDecision> _onNavigationRequest(NavigationRequest request) {
    if (request.url.startsWith('')) return NavigationDecision.prevent;

    return NavigationDecision.navigate;
  } */
}
