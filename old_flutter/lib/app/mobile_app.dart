import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_theme.dart';
import 'package:service_marketplace_au_frontend/routing/mobile_router.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/developer_security_gate.dart';

class MobileApp extends StatefulWidget {
  const MobileApp({super.key});

  @override
  State<MobileApp> createState() => _MobileAppState();
}

class _MobileAppState extends State<MobileApp> {
  final SecurityBackButtonDispatcher _backButtonDispatcher =
      SecurityBackButtonDispatcher();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routeInformationProvider: mobileRouter.routeInformationProvider,
      routeInformationParser: mobileRouter.routeInformationParser,
      routerDelegate: mobileRouter.routerDelegate,
      backButtonDispatcher: _backButtonDispatcher,
      builder: (context, child) {
        return DeveloperSecurityGate(
          onRestrictionChanged: (isBlocked) {
            _backButtonDispatcher.isBlocked = isBlocked;
          },
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

