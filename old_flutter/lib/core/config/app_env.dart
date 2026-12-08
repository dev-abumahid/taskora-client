import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized environment configuration helper.
///
/// Priority:
/// 1. Compile-time environment (--dart-define / --dart-define-from-file)
/// 2. Loaded dotenv instance (for local dev fallback)
/// 3. Default fallback values
class AppEnv {
  AppEnv._();

  // BASE_URL
  static const String _envBaseUrl = String.fromEnvironment('BASE_URL');
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (dotenv.isInitialized && (dotenv.env['BASE_URL']?.isNotEmpty ?? false)) {
      return dotenv.env['BASE_URL']!;
    }
    return 'https://api.taskoraa.online/api';
  }

  // SOCKET_IO_BASE_URL
  static const String _envSocketIoBaseUrl =
      String.fromEnvironment('SOCKET_IO_BASE_URL');
  static String get socketIoBaseUrl {
    if (_envSocketIoBaseUrl.isNotEmpty) return _envSocketIoBaseUrl;
    if (dotenv.isInitialized &&
        (dotenv.env['SOCKET_IO_BASE_URL']?.isNotEmpty ?? false)) {
      return dotenv.env['SOCKET_IO_BASE_URL']!;
    }
    return 'https://api.qa.taskoraservices.com.au/chat';
  }

  // AI_BASE_URL
  static const String _envAiBaseUrl = String.fromEnvironment('AI_BASE_URL');
  static String get aiBaseUrl {
    if (_envAiBaseUrl.isNotEmpty) return _envAiBaseUrl;
    if (dotenv.isInitialized &&
        (dotenv.env['AI_BASE_URL']?.isNotEmpty ?? false)) {
      return dotenv.env['AI_BASE_URL']!;
    }
    return 'https://ai.taskoraservices.com.au';
  }

  // SUPABASE_URL
  static const String _envSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static String get supabaseUrl {
    if (_envSupabaseUrl.isNotEmpty) return _envSupabaseUrl;
    if (dotenv.isInitialized &&
        (dotenv.env['SUPABASE_URL']?.isNotEmpty ?? false)) {
      return dotenv.env['SUPABASE_URL']!;
    }
    return 'https://xtftlfyjgblxfqkdjpph.supabase.co';
  }

  // SUPABASE_ANON_KEY
  static const String _envSupabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
  static String get supabaseAnonKey {
    if (_envSupabaseAnonKey.isNotEmpty) return _envSupabaseAnonKey;
    if (dotenv.isInitialized &&
        (dotenv.env['SUPABASE_ANON_KEY']?.isNotEmpty ?? false)) {
      return dotenv.env['SUPABASE_ANON_KEY']!;
    }
    return 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inh0ZnRsZnlqZ2JseGZxa2RqcHBoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTM0MjUwNDEsImV4cCI6MjEwOTAwMTA0MX0.d22omFs-DpgUqOYtibQGGNwg4Z1pyHxtLUmGfykjZUY';
  }

  // SUPABASE_CALLBACK_URL
  static const String _envCallbackUrl =
      String.fromEnvironment('SUPABASE_CALLBACK_URL');
  static String? get supabaseCallbackUrl {
    if (_envCallbackUrl.isNotEmpty) return _envCallbackUrl;
    if (dotenv.isInitialized) return dotenv.env['SUPABASE_CALLBACK_URL'];
    return null;
  }

  // SUPABASE_PASSWORD_RESET_URL
  static const String _envPasswordResetUrl =
      String.fromEnvironment('SUPABASE_PASSWORD_RESET_URL');
  static String? get supabasePasswordResetUrl {
    if (_envPasswordResetUrl.isNotEmpty) return _envPasswordResetUrl;
    if (dotenv.isInitialized) return dotenv.env['SUPABASE_PASSWORD_RESET_URL'];
    return null;
  }

  // SUPABASE_EMAIL_CONFIRM_URL
  static const String _envEmailConfirmUrl =
      String.fromEnvironment('SUPABASE_EMAIL_CONFIRM_URL');
  static String? get supabaseEmailConfirmUrl {
    if (_envEmailConfirmUrl.isNotEmpty) return _envEmailConfirmUrl;
    if (dotenv.isInitialized) return dotenv.env['SUPABASE_EMAIL_CONFIRM_URL'];
    return null;
  }

  // FACEBOOK_APP_ID (public client ID for Web Messenger Send Dialog)
  static const String _envFacebookAppId =
      String.fromEnvironment('FACEBOOK_APP_ID');
  static String get facebookAppId {
    if (_envFacebookAppId.isNotEmpty) return _envFacebookAppId;
    if (dotenv.isInitialized &&
        (dotenv.env['FACEBOOK_APP_ID']?.isNotEmpty ?? false)) {
      return dotenv.env['FACEBOOK_APP_ID']!;
    }
    return '1485222250246836';
  }

  // FACEBOOK_REDIRECT_URI
  static const String _envFacebookRedirectUri =
      String.fromEnvironment('FACEBOOK_REDIRECT_URI');
  static String get facebookRedirectUri {
    if (_envFacebookRedirectUri.isNotEmpty) return _envFacebookRedirectUri;
    if (dotenv.isInitialized &&
        (dotenv.env['FACEBOOK_REDIRECT_URI']?.isNotEmpty ?? false)) {
      return dotenv.env['FACEBOOK_REDIRECT_URI']!;
    }
    return 'https://taskoraa.online/';
  }

  // GOOGLE_WEB_CLIENT_ID (public OAuth client ID)
  static const String _envGoogleWebClientId =
      String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static String get googleWebClientId {
    if (_envGoogleWebClientId.isNotEmpty) return _envGoogleWebClientId;
    if (dotenv.isInitialized &&
        (dotenv.env['GOOGLE_WEB_CLIENT_ID']?.isNotEmpty ?? false)) {
      return dotenv.env['GOOGLE_WEB_CLIENT_ID']!;
    }
    return '90526822401-4j4d47jj3okjslpjvn84liu5ehehdmef.apps.googleusercontent.com';
  }

  // GOOGLE_IOS_CLIENT_ID (public OAuth client ID)
  static const String _envGoogleIosClientId =
      String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static String get googleIosClientId {
    if (_envGoogleIosClientId.isNotEmpty) return _envGoogleIosClientId;
    if (dotenv.isInitialized &&
        (dotenv.env['GOOGLE_IOS_CLIENT_ID']?.isNotEmpty ?? false)) {
      return dotenv.env['GOOGLE_IOS_CLIENT_ID']!;
    }
    return '90526822401-ncfl8j6iejivqf67l422ei2sh6vvukii.apps.googleusercontent.com';
  }
}
