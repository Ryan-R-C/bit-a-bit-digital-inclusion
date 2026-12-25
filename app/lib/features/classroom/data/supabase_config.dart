import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Address and public (anon or publishable) key of the Supabase project.
/// They are configuration, never fixed in the code: set both at build time
/// with `--dart-define=SUPABASE_URL=<address>` and
/// `--dart-define=SUPABASE_ANON_KEY=<key>`. Without them, entering a class
/// is simulated on the device. The key is public by design (row level
/// security protects the data); the secret key never goes into the app.
const supabaseUrlDefine = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKeyDefine = String.fromEnvironment('SUPABASE_ANON_KEY');

typedef SupabaseConfig = ({String url, String anonKey});

/// The project from [url] and [anonKey], or null when either is missing or
/// the address is not an absolute http(s) one.
SupabaseConfig? supabaseConfig({
  String url = supabaseUrlDefine,
  String anonKey = supabaseAnonKeyDefine,
}) {
  final uri = Uri.tryParse(url.trim());
  final key = anonKey.trim();
  if (uri == null || !uri.hasAuthority || key.isEmpty) return null;
  if (!uri.isScheme('https') && !uri.isScheme('http')) return null;
  return (url: url.trim(), anonKey: key);
}

/// The started Supabase client, or null when the build is not configured.
/// `main` overrides it, so tests and unconfigured builds never touch
/// Supabase.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);
