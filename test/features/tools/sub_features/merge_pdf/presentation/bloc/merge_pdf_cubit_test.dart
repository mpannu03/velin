import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/core/task/task.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/models/models.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/bloc/bloc.dart';
import 'package:velin/l10n/app_localizations.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/utils/utils.dart';

import '../../../../../../helpers/helpers.dart';

class MockDocumentFilePicker extends Mock implements DocumentFilePicker;

class MockMergePdfEngine extends Mock implements MergePdfEngine;

class MockTaskManager extends Mock implements TaskManager;

class MockAppEffectController extends Mock implements AppEffectController;

void main() {
  late AppLocalizations l10n;
  late MockDocumentFilePicker filePicker;
  late MockMergePdfEngine mergePdfEngine;
  late MockTaskManager taskManager;
  late MockAppEffectController effectController;

  setUpAll(() {
    registerFallbackValue(NotificationType.error);
    registerFallbackValue(const UnexpectedFailure());
    registerLocalizedMessageFallback();
    registerFallbackValue(const MergePdfToolInput(filePath: '/test.pdf'));
    registerFallbackValue(File('/output/result.pdf'));
  });

  setUp(() {
    l10n = lookupAppLocalizations(const Locale('en'));
    filePicker = MockDocumentFilePicker();
    mergePdfEngine = MockMergePdfEngine();
    taskManager = MockTaskManager();
    effectController = MockAppEffectController();

    when(
      () => effectController.notifyUser(
        message: any(named: 'message'),
        type: any(named: 'type'),
      ),
    ).thenReturn(null);
  });

  MergePdfCubit buildCubit() {
    return MergePdfCubit(
      filePicker: filePicker,
      mergePdfEngine: mergePdfEngine,
      taskManager: taskManager,
      appEffectController: effectController,
    );
  }

  group('cancellation', () {
    const readyState = MergePdfState(
      inputs: [MergePdfToolInput(filePath: '/docs/one.pdf')],
      outputDirectory: '/output',
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'shows a cancelled notice, not an error, when the task is cancelled',
      build: () {
        when(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        ).thenThrow(const CancelledFailure());

        return buildCubit();
      },
      seed: () => readyState,
      act: (cubit) => cubit.merge(),
      expect: () => [
        readyState.copyWith(isSubmitting: true),
        readyState.copyWith(isSubmitting: false),
      ],
      verify: (cubit) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsTaskCancelled),
            ),
            type: NotificationType.info,
          ),
        ).called(1);
        verifyNever(
          () => effectController.notifyUser(
            message: any(named: 'message'),
            type: NotificationType.error,
          ),
        );
        expect(cubit.task.status.value, ToolTaskStatus.idle);
      },
    );

    test('closing the cubit cancels the running task', () async {
      final release = Completer<void>();

      when(
        () => taskManager.submit(
          id: any(named: 'id'),
          title: any(named: 'title'),
          operation: any(named: 'operation'),
        ),
      ).thenAnswer((_) => release.future);
      when(() => taskManager.cancel(any())).thenReturn(null);

      final cubit = buildCubit()..emit(readyState);

      unawaited(cubit.merge());
      await pumpEventQueue();

      expect(cubit.task.status.value.phase, ToolTaskPhase.queued);

      await cubit.close();

      verify(() => taskManager.cancel(any(that: startsWith('merge-pdf-'))))
          .called(1);

      release.complete();
    });
  });

  group('overwrite confirmation', () {
    late Directory tempDir;
    late File existing;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('velin_merge_cubit_');
      existing = File('${tempDir.path}${Platform.pathSeparator}merged.pdf')
        ..writeAsStringSync('keep me');
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    MergePdfState stateWritingTo(File output) => MergePdfState(
      inputs: const [MergePdfToolInput(filePath: '/docs/one.pdf')],
      outputDirectory: output.parent.path,
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'does nothing when the user declines to replace an existing file',
      build: () {
        when(
          () => effectController.confirm(
            title: any(named: 'title'),
            message: any(named: 'message'),
            confirmLabel: any(named: 'confirmLabel'),
            isDestructive: true,
          ),
        ).thenAnswer((_) async => false);

        return buildCubit();
      },
      seed: () => stateWritingTo(existing),
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) {
        verifyNever(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        );
        expect(existing.readAsStringSync(), 'keep me');
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'merges after the user agrees to replace an existing file',
      build: () {
        when(
          () => effectController.confirm(
            title: any(named: 'title'),
            message: any(
              named: 'message',
              that: localizes(l10n.toolsOverwriteMessage('merged.pdf')),
            ),
            confirmLabel: any(named: 'confirmLabel'),
            isDestructive: true,
          ),
        ).thenAnswer((_) async => true);
        when(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        ).thenAnswer((_) async {});

        return buildCubit();
      },
      seed: () => stateWritingTo(existing),
      act: (cubit) => cubit.merge(),
      verify: (_) {
        verify(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        ).called(1);
      },
    );
  });

  void stubSuccessfulTaskSubmission() {
    when(
      () => taskManager.submit(
        id: any(named: 'id'),
        title: any(named: 'title'),
        operation: any(named: 'operation'),
      ),
    ).thenAnswer((invocation) async {
      final operation = invocation.namedArguments[#operation] as TaskOperation;

      await operation(TaskContext.detached());
    });
  }

  group('pickFiles', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'adds selected files and sets output directory from first file',
      build: () {
        when(() => filePicker.pickFiles(allowedExtensions: ['pdf'])).thenAnswer(
          (_) async =>
              const Success(['/documents/one.pdf', '/documents/two.pdf']),
        );

        return buildCubit();
      },
      act: (cubit) => cubit.pickFiles(),
      expect: () => [
        MergePdfState(
          inputs: const [
            MergePdfToolInput(filePath: '/documents/one.pdf'),
            MergePdfToolInput(filePath: '/documents/two.pdf'),
          ],
          outputDirectory: directoryWithTrailingSeparator('/documents/one.pdf'),
        ),
      ],
      verify: (_) {
        verify(() => filePicker.pickFiles(allowedExtensions: ['pdf']))
            .called(1);
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'appends selected files to existing inputs',
      build: () {
        when(() => filePicker.pickFiles(allowedExtensions: ['pdf']))
            .thenAnswer((_) async => const Success(['/documents/two.pdf']));

        return MergePdfCubit(
          filePicker: filePicker,
          mergePdfEngine: mergePdfEngine,
          taskManager: taskManager,
          appEffectController: effectController,
        )..emit(
          const MergePdfState(
            inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
            outputDirectory: '/output',
          ),
        );
      },
      act: (cubit) => cubit.pickFiles(),
      expect: () => [
        const MergePdfState(
          inputs: [
            MergePdfToolInput(filePath: '/documents/one.pdf'),
            MergePdfToolInput(filePath: '/documents/two.pdf'),
          ],
          outputDirectory: '/output',
        ),
      ],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'does not emit when picker returns an empty list',
      build: () {
        when(() => filePicker.pickFiles(allowedExtensions: ['pdf']))
            .thenAnswer((_) async => const Success([]));

        return buildCubit();
      },
      act: (cubit) => cubit.pickFiles(),
      expect: () => const <Object>[],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'does not emit when picker is cancelled',
      build: () {
        when(() => filePicker.pickFiles(allowedExtensions: ['pdf']))
            .thenAnswer((_) async => const Success(<String>[]));

        return buildCubit();
      },
      act: (cubit) => cubit.pickFiles(),
      expect: () => const <Object>[],
      verify: (_) {
        verifyNever(
          () => effectController.notifyUser(
            message: any(named: 'message'),
            type: any(named: 'type'),
          ),
        );
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'notifies error for unexpected picker failure',
      build: () {
        when(() => filePicker.pickFiles(allowedExtensions: ['pdf']))
            .thenAnswer((_) async => const Failure(UnexpectedFailure()));

        return buildCubit();
      },
      act: (cubit) => cubit.pickFiles(),
      expect: () => const <Object>[],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.errorUnexpected),
            ),
            type: NotificationType.error,
          ),
        ).called(1);
      },
    );
  });

  group('removeFile', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'removes file at index',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(filePath: '/documents/one.pdf'),
          MergePdfToolInput(filePath: '/documents/two.pdf'),
          MergePdfToolInput(filePath: '/documents/three.pdf'),
        ],
      ),
      act: (cubit) => cubit.removeFile(1),
      expect: () => [
        const MergePdfState(
          inputs: [
            MergePdfToolInput(filePath: '/documents/one.pdf'),
            MergePdfToolInput(filePath: '/documents/three.pdf'),
          ],
        ),
      ],
    );
  });

  group('reorderFiles', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'moves file to the new index',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(filePath: '/documents/one.pdf'),
          MergePdfToolInput(filePath: '/documents/two.pdf'),
          MergePdfToolInput(filePath: '/documents/three.pdf'),
        ],
      ),
      act: (cubit) => cubit.reorderFiles(0, 2),
      expect: () => [
        const MergePdfState(
          inputs: [
            MergePdfToolInput(filePath: '/documents/two.pdf'),
            MergePdfToolInput(filePath: '/documents/three.pdf'),
            MergePdfToolInput(filePath: '/documents/one.pdf'),
          ],
        ),
      ],
    );
  });

  group('updatePageSelection', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'updates page selection for the requested file',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(filePath: '/documents/one.pdf'),
          MergePdfToolInput(filePath: '/documents/two.pdf'),
        ],
      ),
      act: (cubit) => cubit.updatePageSelection(1, '2-5'),
      expect: () => [
        const MergePdfState(
          inputs: [
            MergePdfToolInput(filePath: '/documents/one.pdf'),
            MergePdfToolInput(
              filePath: '/documents/two.pdf',
              pageSelection: '2-5',
            ),
          ],
        ),
      ],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'can replace an existing page selection',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(
            filePath: '/documents/one.pdf',
            pageSelection: '1-5',
          ),
        ],
      ),
      act: (cubit) => cubit.updatePageSelection(0, 'odd'),
      expect: () => [
        const MergePdfState(
          inputs: [
            MergePdfToolInput(
              filePath: '/documents/one.pdf',
              pageSelection: 'odd',
            ),
          ],
        ),
      ],
    );
  });

  group('updateOutputFileName', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'normalizes output file name',
      build: buildCubit,
      act: (cubit) => cubit.updateOutputFileName('merged'),
      expect: () => [const MergePdfState()],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'preserves an existing pdf extension',
      build: buildCubit,
      act: (cubit) => cubit.updateOutputFileName('final.pdf'),
      expect: () => [const MergePdfState(outputFileName: 'final.pdf')],
    );
  });

  group('pickOutputDirectory', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'updates output directory on success',
      build: () {
        when(() => filePicker.pickDirectory())
            .thenAnswer((_) async => const Success('/output'));

        return buildCubit();
      },
      act: (cubit) => cubit.pickOutputDirectory(),
      expect: () => [const MergePdfState(outputDirectory: '/output')],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'does not emit when directory picker is cancelled',
      build: () {
        when(() => filePicker.pickDirectory())
            .thenAnswer((_) async => const Success(null));

        return buildCubit();
      },
      act: (cubit) => cubit.pickOutputDirectory(),
      expect: () => const <Object>[],
      verify: (_) {
        verifyNever(
          () => effectController.notifyUser(
            message: any(named: 'message'),
            type: any(named: 'type'),
          ),
        );
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'notifies error for unexpected directory picker failure',
      build: () {
        when(() => filePicker.pickDirectory())
            .thenAnswer((_) async => const Failure(UnexpectedFailure()));

        return buildCubit();
      },
      act: (cubit) => cubit.pickOutputDirectory(),
      expect: () => const <Object>[],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.errorUnexpected),
            ),
            type: NotificationType.error,
          ),
        ).called(1);
      },
    );
  });

  group('merge', () {
    blocTest<MergePdfCubit, MergePdfState>(
      'warns when no input files are selected',
      build: buildCubit,
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergeWarningNoFiles),
            ),
            type: NotificationType.warning,
          ),
        ).called(1);

        verifyNever(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        );
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'warns when output directory is missing',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
      ),
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergeWarningNoFolder),
            ),
            type: NotificationType.warning,
          ),
        ).called(1);
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'warns when output file name is empty',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
        outputDirectory: '/output',
        outputFileName: '',
      ),
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergeWarningNoFileName),
            ),
            type: NotificationType.warning,
          ),
        ).called(1);
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'warns when a page selection is invalid',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(filePath: 'one.pdf', pageSelection: 'not-valid'),
        ],
        outputDirectory: '/output',
      ),
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergePageSelectionInvalid('one.pdf')),
            ),
            type: NotificationType.error,
          ),
        ).called(1);

        verifyNever(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        );
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'merges successfully with mapped inputs and output file',
      build: () {
        stubSuccessfulTaskSubmission();

        when(
          () => mergePdfEngine.merge(
            inputs: any(named: 'inputs'),
            outputFile: any(named: 'outputFile'),
            context: any(named: 'context'),
          ),
        ).thenAnswer((_) async {
          return File('/output/result.pdf');
        });

        return buildCubit();
      },
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(
            filePath: '/documents/one.pdf',
            pageSelection: '1-5',
          ),
          MergePdfToolInput(filePath: '/documents/two.pdf'),
        ],
        outputDirectory: '/output',
        outputFileName: 'result.pdf',
      ),
      act: (cubit) => cubit.merge(),
      expect: () => [
        const MergePdfState(
          inputs: [
            MergePdfToolInput(
              filePath: '/documents/one.pdf',
              pageSelection: '1-5',
            ),
            MergePdfToolInput(filePath: '/documents/two.pdf'),
          ],
          outputDirectory: '/output',
          outputFileName: 'result.pdf',
          isSubmitting: true,
        ),
        const MergePdfState(
          inputs: [
            MergePdfToolInput(
              filePath: '/documents/one.pdf',
              pageSelection: '1-5',
            ),
            MergePdfToolInput(filePath: '/documents/two.pdf'),
          ],
          outputDirectory: '/output',
          outputFileName: 'result.pdf',
        ),
      ],
      verify: (_) {
        final captured = verify(
          () => mergePdfEngine.merge(
            inputs: captureAny(named: 'inputs'),
            outputFile: captureAny(named: 'outputFile'),
            context: any(named: 'context'),
          ),
        ).captured;

        final inputs = captured[0] as List<MergePdfInput>;
        final outputFile = captured[1] as File;

        expect(inputs, hasLength(2));
        expect(inputs[0].file.path, '/documents/one.pdf');
        expect(inputs[0].selection, isNotNull);
        expect(inputs[1].file.path, '/documents/two.pdf');
        expect(inputs[1].selection, isNull);

        expect(
          outputFile.path,
          '${'/output'}${Platform.pathSeparator}result.pdf',
        );

        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergeSuccess),
            ),
            type: NotificationType.success,
          ),
        ).called(1);
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'notifies error when engine fails',
      build: () {
        when(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        ).thenAnswer((invocation) async {
          final operation =
              invocation.namedArguments[#operation] as TaskOperation;

          await operation(TaskContext.detached());
        });

        when(
          () => mergePdfEngine.merge(
            inputs: any(named: 'inputs'),
            outputFile: any(named: 'outputFile'),
            context: any(named: 'context'),
          ),
        ).thenThrow(Exception('merge failed'));

        return buildCubit();
      },
      seed: () => const MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
        outputDirectory: '/output',
      ),
      act: (cubit) => cubit.merge(),
      expect: () => [
        const MergePdfState(
          inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
          outputDirectory: '/output',
          isSubmitting: true,
        ),
        const MergePdfState(
          inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
          outputDirectory: '/output',
        ),
      ],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergeFailed),
            ),
            type: NotificationType.error,
          ),
        ).called(1);
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'notifies error when task submission fails',
      build: () {
        when(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        ).thenThrow(Exception('task failed'));

        return buildCubit();
      },
      seed: () => const MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
        outputDirectory: '/output',
      ),
      act: (cubit) => cubit.merge(),
      expect: () => [
        const MergePdfState(
          inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
          outputDirectory: '/output',
          isSubmitting: true,
        ),
        const MergePdfState(
          inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
          outputDirectory: '/output',
        ),
      ],
      verify: (_) {
        verify(
          () => effectController.notifyUser(
            message: any(
              named: 'message',
              that: localizes(l10n.toolsMergeFailed),
            ),
            type: NotificationType.error,
          ),
        ).called(1);
      },
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'does nothing when already submitting',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/documents/one.pdf')],
        outputDirectory: '/output',
        isSubmitting: true,
      ),
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) {
        verifyNever(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        );

        verifyNever(
          () => effectController.notifyUser(
            message: any(named: 'message'),
            type: any(named: 'type'),
          ),
        );
      },
    );
  });

  group('choosing pages', () {
    const counted = MergePdfToolInput(filePath: '/docs/a.pdf', pageCount: 3);

    blocTest<MergePdfCubit, MergePdfState>(
      'openFile adds a file to the list, as if it was picked',
      build: buildCubit,
      act: (cubit) => cubit.openFile('/docs/a.pdf'),
      expect: () => const [
        MergePdfState(
          inputs: [MergePdfToolInput(filePath: '/docs/a.pdf')],
          outputDirectory: '/docs/',
        ),
      ],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'counts the pages of a file wherever it is in the list',
      build: buildCubit,
      seed: () => const MergePdfState(
        inputs: [
          MergePdfToolInput(filePath: '/docs/a.pdf'),
          MergePdfToolInput(filePath: '/docs/b.pdf'),
          MergePdfToolInput(filePath: '/docs/a.pdf'),
        ],
      ),
      act: (cubit) => cubit.setPageCount('/docs/a.pdf', 3),
      expect: () => const [
        MergePdfState(
          inputs: [
            counted,
            MergePdfToolInput(filePath: '/docs/b.pdf'),
            counted,
          ],
        ),
      ],
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'togglePage changes only that file',
      build: buildCubit,
      seed: () => const MergePdfState(inputs: [counted, counted]),
      act: (cubit) => cubit.togglePage(1, 2),
      expect: () => [
        MergePdfState(inputs: [counted, counted.togglePage(2)]),
      ],
      verify: (cubit) => expect(cubit.state.totalPages, 5),
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'asks for a page when every page is left out',
      build: buildCubit,
      seed: () => MergePdfState(
        inputs: [counted.withSelectionText('')],
        outputDirectory: '/output',
      ),
      act: (cubit) => cubit.merge(),
      expect: () => const <Object>[],
      verify: (_) => verify(
        () => effectController.notifyUser(
          message: any(
            named: 'message',
            that: localizes(l10n.toolsMergeWarningNoPages),
          ),
          type: NotificationType.warning,
        ),
      ).called(1),
    );

    blocTest<MergePdfCubit, MergePdfState>(
      'merges without the files that are left out',
      build: () {
        registerFallbackValue(<MergePdfInput>[]);
        when(
          () => mergePdfEngine.merge(
            inputs: any(named: 'inputs'),
            outputFile: any(named: 'outputFile'),
            context: any(named: 'context'),
          ),
        ).thenAnswer((_) async => File('/output/merged.pdf'));
        when(
          () => taskManager.submit(
            id: any(named: 'id'),
            title: any(named: 'title'),
            operation: any(named: 'operation'),
          ),
        ).thenAnswer((invocation) async {
          final run = invocation.namedArguments[#operation] as TaskOperation;
          await run(TaskContext());
        });
        return buildCubit();
      },
      seed: () => MergePdfState(
        inputs: [
          counted.withSelectionText(''),
          const MergePdfToolInput(filePath: '/docs/b.pdf'),
        ],
        outputDirectory: '/output',
      ),
      act: (cubit) => cubit.merge(),
      verify: (_) {
        final inputs =
            verify(
                  () => mergePdfEngine.merge(
                    inputs: captureAny(named: 'inputs'),
                    outputFile: any(named: 'outputFile'),
                    context: any(named: 'context'),
                  ),
                ).captured.single
                as List<MergePdfInput>;
        expect(inputs.map((input) => input.file.path), ['/docs/b.pdf']);
      },
    );
  });
}
