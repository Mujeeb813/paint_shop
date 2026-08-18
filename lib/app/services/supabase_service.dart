import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Centralized Supabase configuration and access layer.
///
/// Call [SupabaseService.initialize] once in `main()` before `runApp`.
/// After that, use [SupabaseService.client] anywhere in the app
/// to interact with the Supabase backend.
class SupabaseService {
  SupabaseService._(); // prevent instantiation

  /// The singleton Supabase client.
  ///
  /// Available only after [initialize] has completed.
  static SupabaseClient get client => Supabase.instance.client;

  /// Initializes Supabase with credentials from the `.env` file.
  ///
  /// Must be called **once** before `runApp()`.
  /// Reads `SUPABASE_URL` and `SUPABASE_ANON_KEY` from the
  /// environment file loaded by `flutter_dotenv`.
  static Future<void> initialize() async {
    // Load .env file
    await dotenv.load(fileName: '.env');

    final url = dotenv.env['SUPABASE_URL'];
    final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (url == null || url.isEmpty) {
      throw Exception(
        'SUPABASE_URL is missing from .env file.\n'
        'Add your Supabase project URL to the .env file.',
      );
    }
    if (anonKey == null || anonKey.isEmpty) {
      throw Exception(
        'SUPABASE_ANON_KEY is missing from .env file.\n'
        'Add your Supabase anon/public key to the .env file.',
      );
    }

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,  // ignore: deprecated_member_use
    );
  }
}
