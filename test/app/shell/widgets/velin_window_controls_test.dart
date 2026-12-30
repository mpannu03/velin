import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/app/shell/widgets/widgets.dart';
import 'package:velin/platform/window/app_window.dart';

class MockAppWindow extends Mock implements AppWindow;

void main() {
  late MockAppWindow window;

  setUp(() {
    window = MockAppWindow();
  });

  testWidgets('renders window controls', (tester) async {
    when(() => window.isMaximized()).thenAnswer((_) async => false);

    await tester.pumpWidget(
      MaterialApp(home: VelinWindowControls(window: window)),
    );

    await tester.pump();

    expect(find.byIcon(Icons.remove), findsOneWidget);
    expect(find.byIcon(Icons.crop_square), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('minimize button minimizes window', (tester) async {
    when(() => window.isMaximized()).thenAnswer((_) async => false);

    when(() => window.minimize()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(home: VelinWindowControls(window: window)),
    );

    await tester.tap(find.byIcon(Icons.remove));

    verify(() => window.minimize()).called(1);
  });

  testWidgets('close button closes window', (tester) async {
    when(() => window.isMaximized()).thenAnswer((_) async => false);

    when(() => window.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(home: VelinWindowControls(window: window)),
    );

    await tester.tap(find.byIcon(Icons.close));

    verify(() => window.close()).called(1);
  });

  testWidgets('maximize button maximizes window when not maximized', (
    tester,
  ) async {
    when(() => window.isMaximized()).thenAnswer((_) async => false);
    when(() => window.maximize()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(home: VelinWindowControls(window: window)),
    );

    await tester.tap(find.byIcon(Icons.crop_square));
    await tester.pump();

    verify(() => window.maximize()).called(1);
  });

  testWidgets('resize button un-maximizes window when maximized', (
    tester,
  ) async {
    when(() => window.isMaximized()).thenAnswer((_) async => true);
    when(() => window.unmaximize()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(home: VelinWindowControls(window: window)),
    );

    await tester.pump();

    await tester.tap(find.byIcon(Icons.filter_none));
    await tester.pump();

    verify(() => window.unmaximize()).called(1);
  });
}
