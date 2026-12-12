import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/task/task.dart';

void main() {
  group('TaskContext', () {
    test('throwIfCancelled throws CancelledFailure once cancelled', () {
      final context = TaskContext.detached();

      expect(context.throwIfCancelled, returnsNormally);

      context.token.cancel();

      expect(context.isCancelled, isTrue);
      expect(context.throwIfCancelled, throwsA(isA<CancelledFailure>()));
    });

    test('reportProgress reports a clamped fraction', () {
      final reported = <double>[];
      final context = TaskContext(onProgress: reported.add);

      context
        ..reportProgress(1, 4)
        ..reportProgress(5, 4)
        ..reportProgress(1, 0);

      expect(reported, [0.25, 1.0]);
    });

    test('observedBy shares the token and notifies both listeners', () {
      final outer = <double>[];
      final inner = <double>[];
      final context = TaskContext(onProgress: outer.add);

      final observed = context.observedBy(inner.add)..reportProgress(1, 2);

      expect(outer, [0.5]);
      expect(inner, [0.5]);

      context.token.cancel();
      expect(observed.isCancelled, isTrue);
    });
  });
}
