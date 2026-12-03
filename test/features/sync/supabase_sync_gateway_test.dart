import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kharcha/features/sync/data/supabase_sync_gateway.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('classifySyncError', () {
    test('a refused session is an auth error', () {
      expect(
        classifySyncError(const PostgrestException(message: 'forbidden')),
        isA<SyncAuthException>(),
      );
      expect(
        classifySyncError(
          const PostgrestException(message: 'JWT expired', code: 'PGRST301'),
        ),
        isA<SyncAuthException>(),
      );
      expect(
        classifySyncError(const AuthException('refresh token not found')),
        isA<SyncAuthException>(),
      );
    });

    test('a batch the server refused whole is a rejection', () {
      for (final m in ['invalid_category', 'bad_rows', 'bad_clock']) {
        expect(
          classifySyncError(PostgrestException(message: m, code: 'P0001')),
          isA<SyncRejectedException>(),
          reason: m,
        );
      }
    });

    test('a dead transport is a network error', () {
      for (final e in <Object>[
        const SocketException('no route'),
        TimeoutException('slow'),
      ]) {
        expect(classifySyncError(e), isA<SyncNetworkException>());
      }
    });

    test('Postgres data errors (class 22, 23) are rejections', () {
      for (final c in ['22P02', '23503', '23505']) {
        expect(
          classifySyncError(PostgrestException(message: 'x', code: c)),
          isA<SyncRejectedException>(),
          reason: c,
        );
      }
    });

    test('server faults and PostgREST timeouts are network errors', () {
      for (final c in ['500', '503', '504', 'PGRST000', 'PGRST003']) {
        expect(
          classifySyncError(PostgrestException(message: 'x', code: c)),
          isA<SyncNetworkException>(),
          reason: c,
        );
      }
    });

    test('an http client failure or a dropped auth fetch is network', () {
      expect(
        classifySyncError(http.ClientException('reset')),
        isA<SyncNetworkException>(),
      );
      expect(
        classifySyncError(AuthRetryableFetchException(message: 'offline')),
        isA<SyncNetworkException>(),
      );
    });

    test('any other exception (a bad body) is a rejection', () {
      expect(
        classifySyncError(const FormatException('bad json')),
        isA<SyncRejectedException>(),
      );
    });

    test('an error about the data itself is neither', () {
      expect(
        classifySyncError(
          const PostgrestException(message: 'bad_table', code: 'P0001'),
        ),
        isNull,
      );
    });
  });

  test('the pull filter quotes its timestamps', () {
    expect(
      pullAfterFilter(DateTime.utc(2026, 12, 3, 10, 0, 5), 'abc'),
      'server_updated_at.gt."2026-12-03T10:00:05.000Z",'
      'and(server_updated_at.eq."2026-12-03T10:00:05.000Z",id.gt.abc)',
    );
  });
}
