import 'package:flutter/material.dart';

/// Stub used when building for non-web platforms.
/// The real implementation (web_app.dart) is selected via the conditional
/// import in main.dart and transitively brings in dart:html — which is only
/// available on web.
class WebApp extends StatelessWidget {
  const WebApp({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
