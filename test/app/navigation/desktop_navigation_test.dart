import 'package:flutter_test/flutter_test.dart';

import 'package:velin/app/navigation/app_navigation.dart';
import 'package:velin/app/navigation/desktop_navigation.dart';

import '../../helpers/helpers.dart';

void main() {
  group('DesktopNavigation', () {
    testWidgets('renders all navigation items', (tester) async {
      await pumpApp(
        tester,
        DesktopNavigation(
          selectedItem: AppNavigationItem.home,
          onItemSelected: (_) {},
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      // Open documents are the tabs in the title bar.
      expect(find.text('Reader'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Tools'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('calls onItemSelected when an item is tapped', (tester) async {
      AppNavigationItem? selectedItem;

      await pumpApp(
        tester,
        DesktopNavigation(
          selectedItem: AppNavigationItem.home,
          onItemSelected: (item) => selectedItem = item,
        ),
      );

      await tester.tap(find.text('Tools'));
      await tester.pump();

      expect(selectedItem, AppNavigationItem.tools);

      await tester.tap(find.text('Settings'));
      await tester.pump();

      expect(selectedItem, AppNavigationItem.settings);
    });
  });
}
