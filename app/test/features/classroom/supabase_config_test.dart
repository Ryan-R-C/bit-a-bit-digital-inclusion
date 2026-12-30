import 'package:app/features/classroom/data/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('without configuration there is no Supabase project', () {
    expect(supabaseConfig(), isNull);
    expect(supabaseConfig(url: 'https://project.test'), isNull);
    expect(supabaseConfig(anonKey: 'public-key'), isNull);
    expect(supabaseConfig(url: 'https://project.test', anonKey: '  '), isNull);
  });

  test('refuses an address that is not absolute http(s)', () {
    for (final url in ['not a url', 'project.test', 'ftp://project.test']) {
      expect(supabaseConfig(url: url, anonKey: 'public-key'), isNull);
    }
  });

  test('reads the address and the public key from the configuration', () {
    final config = supabaseConfig(
      url: ' https://project.test ',
      anonKey: ' public-key ',
    );

    expect(config?.url, 'https://project.test');
    expect(config?.anonKey, 'public-key');
  });
}
