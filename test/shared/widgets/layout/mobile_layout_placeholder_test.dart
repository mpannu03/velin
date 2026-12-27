import 'package:flutter_test/flutter_test.dart';
import 'package:velin/shared/widgets/widgets.dart';

import '../../../helpers/helpers.dart';

void main() {
  testWidgets('says the screen is not available on mobile yet', (tester) async {
    await pumpApp(tester, const MobileLayoutPlaceholder());

    expect(find.text(testL10n.mobileLayoutUnavailable), findsOneWidget);
  });
}
