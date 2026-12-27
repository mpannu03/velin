import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/widgets/recent_helpers.dart';

import '../../../helpers/helpers.dart';

void main() {
  // The app gets date data through flutter_localizations; load it here.
  setUpAll(() => initializeDateFormatting('en'));

  group('relativeTime', () {
    final now = DateTime(2026, 11, 8, 12);

    String ago(Duration duration) =>
        relativeTime(now.subtract(duration), testL10n, now: now);

    test('uses short relative forms for recent times', () {
      expect(ago(const Duration(seconds: 20)), 'Just now');
      expect(ago(const Duration(minutes: 5)), '5m ago');
      expect(ago(const Duration(hours: 3)), '3h ago');
      expect(ago(const Duration(days: 1)), 'Yesterday');
      expect(ago(const Duration(days: 4)), '4d ago');
      expect(ago(const Duration(days: 15)), '2w ago');
    });

    test('treats future times as just now', () {
      expect(
        relativeTime(now.add(const Duration(hours: 1)), testL10n, now: now),
        'Just now',
      );
    });

    test('shows a localized date for older times', () {
      expect(ago(const Duration(days: 60)), 'Sep 9, 2026');
    });
  });

  group('shortFolder', () {
    for (final (path, folder) in [
      (r'C:\Users\ada\Documents\Contracts\lease.pdf', 'Documents › Contracts'),
      ('/home/ada/Books/Classics/Austen/emma.pdf', 'Classics › Austen'),
      (r'D:\Scans\2026\May\bill.pdf', '2026 › May'),
      ('/home/ada/emma.pdf', 'home › ada'),
      ('emma.pdf', ''),
    ]) {
      test('of $path is "$folder"', () => expect(shortFolder(path), folder));
    }
  });

  group('isFinished', () {
    RecentDocument document(int page, int count) => RecentDocument(
      path: '/a.pdf',
      pageCount: count,
      currentPage: page,
      lastOpenedAt: DateTime(2026),
      documentType: DocumentType.pdf,
    );

    test('is true on the last page only', () {
      expect(isFinished(document(9, 10)), isFalse);
      expect(isFinished(document(10, 10)), isTrue);
    });

    test('is false while the page count is not known', () {
      expect(isFinished(document(1, 0)), isFalse);
    });
  });
}
