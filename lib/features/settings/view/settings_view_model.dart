import 'package:equatable/equatable.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/bloc/bloc.dart';

/// What the settings screen shows.
class SettingsViewModel extends Equatable {
  const SettingsViewModel({
    required this.settings,
    this.isClearingRecents = false,
  });

  /// The view model of [state].
  factory SettingsViewModel.fromState(SettingsState state) {
    return SettingsViewModel(
      settings: state.settings,
      isClearingRecents: state.isClearingRecents,
    );
  }

  final AppSettings settings;
  final bool isClearingRecents;

  @override
  List<Object?> get props => [settings, isClearingRecents];
}
