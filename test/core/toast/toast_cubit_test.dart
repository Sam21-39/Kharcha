import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';

void main() {
  blocTest<ToastCubit, Toast?>(
    'a new toast replaces the old one',
    build: ToastCubit.new,
    act: (c) {
      c
        ..show(Toast(message: 'one'))
        ..show(Toast(message: 'two'));
    },
    verify: (c) => expect(c.state?.message, 'two'),
    expect: () => [
      isA<Toast>().having((t) => t.message, 'message', 'one'),
      isA<Toast>().having((t) => t.message, 'message', 'two'),
    ],
  );

  test('Undo runs once, however often it is tapped', () {
    final c = ToastCubit();
    var undone = 0;
    c
      ..show(
        Toast(
          message: 'Deleted',
          actionLabel: 'Undo',
          onAction: () => undone++,
        ),
      )
      ..runAction()
      ..runAction();
    expect(undone, 1);
    expect(c.state, isNull);
  });

  test('hides after 4 s, or 6 s with an action', () {
    fakeAsync((async) {
      final c = ToastCubit()..show(Toast(message: 'Saved'));
      async.elapse(const Duration(milliseconds: 3999));
      expect(c.state, isNotNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(c.state, isNull);

      c.show(Toast(message: 'Deleted', actionLabel: 'Undo', onAction: () {}));
      async.elapse(const Duration(seconds: 5));
      expect(c.state, isNotNull);
      async.elapse(const Duration(seconds: 1));
      expect(c.state, isNull);
    });
  });

  test('an old toast cannot hide its replacement', () {
    fakeAsync((async) {
      final c = ToastCubit();
      final first = Toast(message: 'one');
      c.show(first);
      async.elapse(const Duration(seconds: 3));
      final second = Toast(message: 'two');
      c.show(second);
      async.elapse(const Duration(seconds: 3));
      // The first toast's 4 s are over, the second's are not.
      expect(c.state, same(second));
      c.dismiss(first);
      expect(c.state, same(second));
    });
  });

  test('an action that throws, sync or async, shows a failed toast', () async {
    final c = ToastCubit();
    addTearDown(c.close);
    c
      ..show(
        Toast(
          message: 'a',
          actionLabel: 'Undo',
          onAction: () => throw StateError('x'),
        ),
      )
      ..runAction();
    await pumpEventQueue();
    expect(c.state?.kind, ToastKind.failed);
    c
      ..show(
        Toast(
          message: 'b',
          actionLabel: 'Undo',
          onAction: () async => throw StateError('disk'),
        ),
      )
      ..runAction();
    await pumpEventQueue();
    expect(c.state?.kind, ToastKind.failed);
    c.dismiss();
  });

  test('hold keeps a toast well past its normal time', () {
    fakeAsync((async) {
      final c = ToastCubit();
      final t = Toast(message: 'x');
      c
        ..show(t)
        ..hold(t);
      async.elapse(const Duration(seconds: 10));
      expect(c.state, same(t));
      async.elapse(const Duration(seconds: 21));
      expect(c.state, isNull);
      unawaited(c.close());
    });
  });
}
