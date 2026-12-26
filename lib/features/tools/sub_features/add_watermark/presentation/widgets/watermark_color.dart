import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/add_watermark/domain/domain.dart';

/// Parses `#RRGGBB`, falling back to transparent when the value is not a
/// color the engine would accept.
Color colorFromHex(String hex) {
  if (!isHexColor(hex)) return Colors.transparent;

  return Color(0xff000000 | int.parse(normalizeHexColor(hex), radix: 16));
}

/// Picks black or white so the checkmark and eyedropper stay readable.
Color contrastColorFromHex(String hex) {
  return colorFromHex(hex).computeLuminance() > 0.5
      ? Colors.black
      : Colors.white;
}
