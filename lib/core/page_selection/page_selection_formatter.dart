/// Writes [pages] the way `PageSelectionParser` reads them: runs as ranges,
/// in the given order, e.g. `1-3, 7, 9-8`.
String formatPageSelection(List<int> pages) {
  final parts = <String>[];

  var start = 0;
  while (start < pages.length) {
    var end = start;
    final step = start + 1 < pages.length ? pages[start + 1] - pages[start] : 0;

    if (step.abs() == 1) {
      while (end + 1 < pages.length && pages[end + 1] - pages[end] == step) {
        end++;
      }
    }

    parts.add(
      start == end ? '${pages[start]}' : '${pages[start]}-${pages[end]}',
    );
    start = end + 1;
  }

  return parts.join(', ');
}
