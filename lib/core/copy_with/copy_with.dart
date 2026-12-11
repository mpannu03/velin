/// Helpers for `copyWith` methods with nullable fields.
///
/// A nullable parameter cannot tell "left out" from "set to null", so it
/// defaults to [unset] instead:
///
/// ```dart
/// State copyWith({Object? outputDirectory = unset}) => State(
///   outputDirectory: copyNullable(outputDirectory, this.outputDirectory),
/// );
/// ```
///
/// `copyWith()` keeps the field, `copyWith(outputDirectory: null)` clears it.
library;

/// The default of a nullable `copyWith` parameter: "keep the current value".
const Object unset = _Unset();

/// [value], unless it was left at [unset]; then [current].
T? copyNullable<T>(Object? value, T? current) =>
    identical(value, unset) ? current : value as T?;

final class _Unset {
  const _Unset();
}
