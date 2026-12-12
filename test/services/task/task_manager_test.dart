import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/task/task.dart';
import 'package:velin/services/task/task.dart';

void main() {
  late TaskManager taskManager;

  setUp(() {
    taskManager = TaskManager();
  });

  tearDown(() async {
    await taskManager.dispose();
  });

  test('submits a task as queued and then completes it', () async {
    final states = <List<AppTask>>[];

    final subscription = taskManager.tasks.listen(states.add);

    unawaited(
      taskManager.submit(
        id: 'task-1',
        title: 'Merge PDF',
        operation: (_) async {},
      ),
    );

    await _waitUntil(
      () => taskManager.currentTasks.single.status == TaskStatus.completed,
    );

    expect(states.last.single.status, TaskStatus.completed);

    await subscription.cancel();
  });

  test('marks a failed task as failed', () async {
    final future = taskManager.submit(
      id: 'task-1',
      title: 'Merge PDF',
      operation: (_) async {
        throw Exception('Something went wrong');
      },
    );

    await expectLater(future, throwsA(isA<Exception>()));

    await _waitUntil(
      () => taskManager.currentTasks.single.status == TaskStatus.failed,
    );

    final task = taskManager.currentTasks.single;

    expect(task.status, TaskStatus.failed);
    expect(task.error, isA<Exception>());
  });

  group('failure mapping and logging', () {
    late List<LogRecord> records;
    late StreamSubscription<LogRecord> logSubscription;

    setUp(() {
      Logger.root.level = Level.ALL;
      records = [];
      logSubscription = Logger.root.onRecord.listen(records.add);
    });

    tearDown(() => logSubscription.cancel());

    test('completes with a mapped AppFailure', () async {
      final future = taskManager.submit(
        id: 'task-1',
        title: 'merge-pdf',
        operation: (_) async => throw const PathNotFoundException(
          '/gone.pdf',
          OSError('missing', 2),
        ),
      );

      await expectLater(future, throwsA(isA<FileNotFoundFailure>()));

      expect(taskManager.currentTasks.single.error, isA<FileNotFoundFailure>());
    });

    test('logs an expected failure at info level', () async {
      final future = taskManager.submit(
        id: 'task-1',
        title: 'merge-pdf',
        operation: (_) async => throw const WrongPasswordFailure(),
      );

      await expectLater(future, throwsA(isA<WrongPasswordFailure>()));

      final record = records.single;

      expect(record.loggerName, 'velin.task');
      expect(record.level, Level.INFO);
      expect(record.message, contains('merge-pdf'));
    });

    test(
      'logs an unexpected failure once, as severe, with its stack',
      () async {
        final error = StateError('bug');

        final future = taskManager.submit(
          id: 'task-1',
          title: 'merge-pdf',
          operation: (_) async => throw error,
        );

        await expectLater(
          future,
          throwsA(
            isA<UnexpectedFailure>().having(
              (f) => f.cause,
              'cause',
              same(error),
            ),
          ),
        );

        final record = records.single;

        expect(record.level, Level.SEVERE);
        expect(record.error, same(error));
        expect(record.stackTrace, isNotNull);
      },
    );
  });

  test('runs tasks sequentially', () async {
    final events = <String>[];

    final firstCompleter = Completer<void>();

    unawaited(
      taskManager.submit(
        id: 'task-1',
        title: 'Task 1',
        operation: (_) async {
          events.add('task-1-started');
          await firstCompleter.future;
          events.add('task-1-finished');
        },
      ),
    );

    unawaited(
      taskManager.submit(
        id: 'task-2',
        title: 'Task 2',
        operation: (_) async {
          events.add('task-2-started');
          events.add('task-2-finished');
        },
      ),
    );

    await _waitUntil(() => events.contains('task-1-started'));

    expect(events, ['task-1-started']);

    firstCompleter.complete();

    await _waitUntil(() => events.contains('task-2-finished'));

    expect(events, [
      'task-1-started',
      'task-1-finished',
      'task-2-started',
      'task-2-finished',
    ]);
  });

  test('continues with the next task after a failure', () async {
    final events = <String>[];

    final failedFuture = taskManager.submit(
      id: 'task-1',
      title: 'Task 1',
      operation: (_) async {
        events.add('task-1');
        throw Exception('Failed');
      },
    );

    final completedFuture = taskManager.submit(
      id: 'task-2',
      title: 'Task 2',
      operation: (_) async {
        events.add('task-2');
      },
    );

    await expectLater(failedFuture, throwsA(isA<Exception>()));
    await completedFuture;

    await _waitUntil(
      () => taskManager.currentTasks.every(
        (task) =>
            task.status == TaskStatus.failed ||
            task.status == TaskStatus.completed,
      ),
    );

    expect(events, ['task-1', 'task-2']);

    expect(taskManager.currentTasks[0].status, TaskStatus.failed);

    expect(taskManager.currentTasks[1].status, TaskStatus.completed);
  });

  test('emits task state changes', () async {
    final states = <TaskStatus>[];

    final subscription = taskManager.tasks.listen((tasks) {
      states.add(tasks.single.status);
    });

    unawaited(
      taskManager.submit(
        id: 'task-1',
        title: 'Merge PDF',
        operation: (_) async {},
      ),
    );

    await _waitUntil(() => states.contains(TaskStatus.completed));

    expect(states, [
      TaskStatus.queued,
      TaskStatus.running,
      TaskStatus.completed,
    ]);

    await subscription.cancel();
  });
}

Future<void> _waitUntil(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 1),
}) async {
  final deadline = DateTime.now().add(timeout);

  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TimeoutException('Condition was not met');
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
