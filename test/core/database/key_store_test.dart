import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/key_store.dart';
import 'package:mocktail/mocktail.dart';

class MockStorage extends Mock implements FlutterSecureStorage;

void main() {
  test('concurrent readOrCreate calls share one key and one write', () async {
    final storage = MockStorage();
    String? stored;
    when(() => storage.read(key: any(named: 'key'))).thenAnswer((_) async {
      final seen = stored; // what the keychain held when asked
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return seen;
    });
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async => stored = i.namedArguments[#value] as String);

    final keys = KeyStore(storage);
    final got = await Future.wait([
      keys.readOrCreate(),
      keys.readOrCreate(),
      keys.readOrCreate(),
    ]);

    expect(got.toSet(), hasLength(1));
    expect(got.first, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(stored, got.first);
    verify(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).called(1);
    // Later calls read what was stored.
    expect(await keys.readOrCreate(), got.first);
  });
}
