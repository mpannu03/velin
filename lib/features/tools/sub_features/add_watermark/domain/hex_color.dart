final _hexColorPattern = RegExp(r'^#?[0-9a-fA-F]{6}$');

/// True for a six-digit hexadecimal color, with or without the leading `#`.
bool isHexColor(String value) => _hexColorPattern.hasMatch(value.trim());

/// Strips the optional leading `#` so the engine always receives the six
/// digits it expects.
String normalizeHexColor(String value) {
  return value.trim().replaceFirst('#', '').toUpperCase();
}
