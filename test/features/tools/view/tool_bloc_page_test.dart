import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

class _CounterCubit extends Cubit<(int, String)> {
  _CounterCubit() : super((0, 'a'));

  void setCount(int count) => emit((count, state.$2));
  void setNote(String note) => emit((state.$1, note));
}

void main() {
  late _CounterCubit cubit;
  late int actionsCreated;
  late int viewBuilds;
  late List<int> shown;

  setUp(() {
    cubit = _CounterCubit();
    actionsCreated = 0;
    viewBuilds = 0;
    shown = [];
  });

  Widget page() {
    return MaterialApp(
      home: ToolBlocPage<_CounterCubit, (int, String), int, VoidCallback>(
        create: () => cubit,
        // The view model only looks at the count, not the note.
        viewModel: (state) => state.$1,
        actions: (context, cubit) {
          actionsCreated++;
          return () => cubit.setCount(cubit.state.$1 + 1);
        },
        view: (count, increment) {
          viewBuilds++;
          shown.add(count);
          return TextButton(onPressed: increment, child: Text('$count'));
        },
      ),
    );
  }

  group('ToolBlocPage', () {
    testWidgets('builds the view from the state and the actions', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      await tester.tap(find.byType(TextButton));
      await tester.pump();

      expect(find.text('1'), findsOneWidget);
      expect(shown, [0, 1]);
    });

    testWidgets('creates the actions once', (tester) async {
      await tester.pumpWidget(page());
      cubit
        ..setCount(1)
        ..setCount(2);
      await tester.pump();

      expect(actionsCreated, 1);
    });

    testWidgets('rebuilds only when the view model changes', (tester) async {
      await tester.pumpWidget(page());
      cubit.setNote('b');
      await tester.pump();

      expect(viewBuilds, 1);
    });

    testWidgets('closes the cubit it created when removed', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpWidget(const SizedBox());

      expect(cubit.isClosed, isTrue);
    });
  });
}
