import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_bridge.dart';

final socketBridgeProvider = Provider<void>((ref) {
  // 1. Grab the current user session from Supabase
  final session = Supabase.instance.client.auth.currentSession;

  if (session != null) {
    // 2. Extract the role from user metadata safely
    final String role =
        session.user.userMetadata?['role'] as String? ?? 'seeker';

    // 3. Initialize the bridge using the provider's ref and extracted role
    SocketBridge.initGlobal(ref, role);
  }

  // Cleanup if the provider is ever disposed
  ref.onDispose(() {
    SocketBridge.dispose();
  });
});
