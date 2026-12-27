part of 'settings_cubit.dart';

@immutable
class SettingsState extends Equatable {
  const SettingsState({required this.settings, this.isClearingRecents = false});

  final AppSettings settings;
  final bool isClearingRecents;

  SettingsState copyWith({AppSettings? settings, bool? isClearingRecents}) {
    return SettingsState(
      settings: settings ?? this.settings,
      isClearingRecents: isClearingRecents ?? this.isClearingRecents,
    );
  }

  @override
  List<Object?> get props => [settings, isClearingRecents];
}
