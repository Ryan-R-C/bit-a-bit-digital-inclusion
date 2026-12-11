/// One design token from a DTCG file (Design Tokens Format Module 2025.10).
final class Token {
  const Token(this.path, this.type, this.value, this.description);

  /// Dot-separated path, e.g. `color.primary`.
  final String path;
  final String type;

  /// Raw `$value`, which may hold aliases such as `{font.weight.bold}`.
  final Object? value;
  final String? description;
}

/// The tokens of one DTCG JSON file, flattened by path.
///
/// Groups may set `$type` for their children. Aliases (`{path}`) are resolved
/// by [resolve], also inside composite values.
final class TokenSet {
  TokenSet._(this.tokens);

  factory TokenSet.fromJson(Map<String, Object?> json) {
    final tokens = <String, Token>{};
    void walk(Map<String, Object?> node, String prefix, String? inherited) {
      final type = node[r'$type'] as String? ?? inherited;
      if (node.containsKey(r'$value')) {
        if (type == null) {
          throw FormatException('Token without \$type', prefix);
        }
        tokens[prefix] = Token(
          prefix,
          type,
          node[r'$value'],
          node[r'$description'] as String?,
        );
        return;
      }
      for (final MapEntry(:key, :value) in node.entries) {
        if (key.startsWith(r'$')) continue;
        if (value is! Map<String, Object?>) {
          throw FormatException('Expected a group or token', '$prefix.$key');
        }
        walk(value, prefix.isEmpty ? key : '$prefix.$key', type);
      }
    }

    walk(json, '', null);
    return TokenSet._(Map.unmodifiable(tokens));
  }

  /// Token types used in `design/tokens/`.
  static const knownTypes = {
    'color',
    'dimension',
    'fontFamily',
    'fontWeight',
    'number',
    'shadow',
    'typography',
  };

  static final _alias = RegExp(r'^\{([^{}]+)\}$');

  final Map<String, Token> tokens;

  Iterable<Token> ofType(String type) =>
      tokens.values.where((t) => t.type == type);

  /// The token at [path] with every alias in its value replaced.
  Token resolve(String path) {
    final token = tokens[path];
    if (token == null) throw ArgumentError.value(path, 'path', 'No such token');
    return Token(
      path,
      token.type,
      _resolve(token.value, {path}),
      token.description,
    );
  }

  /// The `px` value of a dimension token.
  num px(String path) {
    final value = resolve(path).value as Map<String, Object?>;
    if (value['unit'] != 'px') {
      throw FormatException('Expected px', path);
    }
    return value['value']! as num;
  }

  Object? _resolve(Object? value, Set<String> seen) {
    if (value is String) {
      final match = _alias.firstMatch(value);
      if (match == null) return value;
      final target = match.group(1)!;
      if (!seen.add(target)) {
        throw FormatException('Alias cycle', target);
      }
      final token = tokens[target];
      if (token == null) throw FormatException('Unknown alias', target);
      return _resolve(token.value, seen);
    }
    if (value is Map<String, Object?>) {
      return {
        for (final MapEntry(:key, :value) in value.entries)
          key: _resolve(value, {...seen}),
      };
    }
    if (value is List) {
      return [
        for (final v in value) _resolve(v, {...seen}),
      ];
    }
    return value;
  }
}
