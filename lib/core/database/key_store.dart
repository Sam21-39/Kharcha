import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The 256-bit database key, kept in the iOS Keychain.
class KeyStore {
  /// [storage] is injectable for tests.
  new([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const _name = 'kharcha.db.key';
  final FlutterSecureStorage _storage;

  /// Hex key, or null if none was ever stored on this phone.
  Future<String?> read() => _storage.read(key: _name);

  Future<String>? _creating;

  /// Stored key, or a new random one saved first. Concurrent calls share one
  /// run, so two callers never generate two different keys.
  Future<String> readOrCreate() =>
      _creating ??= _readOrCreate().whenComplete(() => _creating = null);

  Future<String> _readOrCreate() async {
    final existing = await read();
    if (existing != null) return existing;
    final rnd = Random.secure();
    final key = List.generate(
      32,
      (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _storage.write(key: _name, value: key);
    return key;
  }
}
