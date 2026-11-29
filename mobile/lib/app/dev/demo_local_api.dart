import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:solacliq/app/dev/mock_persona.dart';

/// A fail-closed, in-process API transport for the client demo build.
///
/// The fixture data is generated from the response examples in
/// `api/openapi.yaml`. Writes receive the contract's success response and
/// are recorded only in this object, so they disappear on process restart.
class DemoLocalApiAdapter implements HttpClientAdapter {
  new({required this.persona, Map<String, Object?>? fixtures})
    : _fixtures = fixtures == null
          ? rootBundle
                .loadString('assets/demo_api_fixtures.json')
                .then(
                  (value) =>
                      Map<String, Object?>.from(jsonDecode(value) as Map),
                )
          : Future.value(fixtures);

  final Future<Map<String, Object?>> _fixtures;
  final MockPersonaInterceptor persona;
  final List<DemoSubmission> submissions = [];
  bool _closed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (_closed) throw StateError('Demo API adapter is closed');
    final path = _localPath(options.uri.path);
    final fixtureMap = await _fixtures;
    final match = _findFixture(fixtureMap, options.method, path);
    if (match == null) {
      return _jsonResponse({
        'title': 'No local demo response for ${options.method} $path',
      }, 501);
    }

    final rawFixture = match.value;
    if (rawFixture is! Map) {
      throw StateError('Invalid local demo fixture for ${match.key}');
    }
    final fixture = Map<String, Object?>.from(rawFixture);
    final status = fixture['status'] as int? ?? 200;
    final examples = Map<String, Object?>.from(
      fixture['examples'] as Map? ?? const {},
    );
    final selected = _exampleName(options, path);
    var data = examples[selected] ?? examples['default'];
    if (data == null && examples.isNotEmpty) data = examples.values.first;

    // The contract intentionally has no separate sales login example. Keep
    // its signed-in account aligned with the sales `/me` example.
    if (path == '/auth/login' && persona.persona.value == MockPersona.sales) {
      final me = _findFixture(fixtureMap, 'GET', '/me');
      if (me != null) {
        final rawMeFixture = me.value;
        if (rawMeFixture is Map && data is Map) {
          final rawMeExamples = rawMeFixture['examples'];
          if (rawMeExamples is Map) {
            final meExamples = Map<String, Object?>.from(rawMeExamples);
            final login = Map<String, Object?>.from(data);
            login['user'] = meExamples['sales'];
            data = login;
          }
        }
      }
    }

    if (options.method != 'GET' && options.method != 'HEAD') {
      submissions.add(
        DemoSubmission(method: options.method, path: path, body: options.data),
      );
    }
    if (status == 204) {
      return ResponseBody.fromBytes(
        const [],
        status,
        headers: const {
          'content-length': ['0'],
        },
      );
    }
    return _jsonResponse(data ?? <String, Object?>{}, status);
  }

  String _exampleName(RequestOptions options, String path) {
    final prefer = options.headers['Prefer']?.toString();
    final preferredExample = RegExp('example=([^,; ]+)')
        .firstMatch(prefer ?? '')
        ?.group(1);
    if (preferredExample != null) return preferredExample;
    if (path == '/orgs/demo/tasks' || path.endsWith('/tasks')) {
      return options.queryParameters['view']?.toString() ?? 'today';
    }
    return 'default';
  }

  MapEntry<String, Object?>? _findFixture(
    Map<String, Object?> fixtures,
    String method,
    String path,
  ) {
    final candidates = fixtures.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));
    for (final entry in candidates) {
      final parts = entry.key.split(' ');
      if (parts.length != 2 || parts.first != method.toUpperCase()) continue;
      final pathPattern = RegExp.escape(parts.last)
          .replaceAll(RegExp(r'\\\{[^}]+\\\}'), '[^/]+');
      final pattern = RegExp('^$pathPattern\$');
      if (pattern.hasMatch(path)) return entry;
    }
    return null;
  }

  String _localPath(String path) {
    final normalized = path.replaceFirst(RegExp(r'^/api/v1(?=/|$)'), '');
    return normalized.isEmpty ? '/' : normalized;
  }

  ResponseBody _jsonResponse(Object? value, int status) =>
      ResponseBody.fromString(
        jsonEncode(value),
        status,
        headers: const {
          'content-type': ['application/json; charset=utf-8'],
        },
      );

  @override
  void close({bool force = false}) {
    _closed = true;
  }
}

/// Upload traffic is also deliberately local in the demo; the API adapter
/// itself never accepts arbitrary storage URLs.
class DemoTransferAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(
    const [],
    200,
    headers: const {
      'content-length': ['0'],
    },
  );

  @override
  void close({bool force = false}) {}
}

@immutable
class DemoSubmission {
  const new({required this.method, required this.path, required this.body});

  final String method;
  final String path;
  final Object? body;
}
