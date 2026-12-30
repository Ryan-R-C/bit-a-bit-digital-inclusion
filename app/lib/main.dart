import 'package:app/app.dart';
import 'package:app/features/classroom/data/supabase_config.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  registerDesignSystemLicenses();
  final client = await _startSupabase();
  runApp(
    ProviderScope(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
      child: const App(),
    ),
  );
}

/// The Supabase client, or null when the build has no project configured.
Future<SupabaseClient?> _startSupabase() async {
  final config = supabaseConfig();
  if (config == null) return null;
  WidgetsFlutterBinding.ensureInitialized();
  final supabase = await Supabase.initialize(
    url: config.url,
    // The parameter takes the anon key too; `anonKey` is deprecated.
    publishableKey: config.anonKey,
    // Nobody signs in by link: a crafted address must not set the session.
    authOptions: const FlutterAuthClientOptions(detectSessionInUri: false),
  );
  return supabase.client;
}
