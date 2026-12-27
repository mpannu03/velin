import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Text the user selected while the dictionary panel is open, to be looked
/// up.
@immutable
class DictionaryLookupRequest extends Equatable {
  const DictionaryLookupRequest({required this.id, required this.text});

  /// Different for every selection, so selecting the same word again is a
  /// new request.
  final int id;
  final String text;

  @override
  List<Object?> get props => [id, text];
}
