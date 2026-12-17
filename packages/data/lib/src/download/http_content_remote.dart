import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'content_remote.dart';

/// Content over HTTP from [baseUri], which comes from configuration
/// (never fixed in the code). Works on Android and on the web.
final class HttpContentRemote implements ContentRemote {
  HttpContentRemote(Uri baseUri, {http.Client? client})
      : _base = baseUri.path.endsWith('/')
            ? baseUri
            : baseUri.replace(path: '${baseUri.path}/'),
        _client = client ?? http.Client();

  final Uri _base;
  final http.Client _client;

  Uri _uri(String path) => _base.resolve(path);

  @override
  Future<String> fetchText(String path) async {
    final http.Response response;
    try {
      response = await _client.get(_uri(path));
    } on http.ClientException catch (e) {
      throw ContentUnavailableException(e.message);
    }
    if (response.statusCode != 200) {
      throw ContentUnavailableException('HTTP ${response.statusCode} $path');
    }
    return utf8.decode(response.bodyBytes);
  }

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) async* {
    final request = http.Request('GET', _uri(path));
    if (start > 0) request.headers['range'] = 'bytes=$start-';
    try {
      final response = await _client.send(request);
      final status = response.statusCode;
      if (status != 200 && status != 206) {
        throw ContentUnavailableException('HTTP $status $path');
      }
      // A server that ignores Range sends the whole file: skip the start.
      var skip = status == 200 ? start : 0;
      await for (final chunk in response.stream) {
        if (skip >= chunk.length) {
          skip -= chunk.length;
          continue;
        }
        yield skip == 0 ? chunk : chunk.sublist(skip);
        skip = 0;
      }
    } on ContentUnavailableException {
      rethrow;
    } on Exception catch (e) {
      // ClientException, or a platform error when the connection drops.
      throw ContentUnavailableException('$e');
    }
  }

  void close() => _client.close();
}
