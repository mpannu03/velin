import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/services/recent/recent.dart';
import 'package:velin/shared/effects/effects.dart';

part 'settings_state.dart';

/// Shows the user's settings and applies each change at once.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._repository,
    required this._recentDocumentService,
    required this._appEffectController,
  }) : super(SettingsState(settings: _repository.current)) {
    _subscription = _repository.changes.listen(
      (settings) => emit(state.copyWith(settings: settings)),
    );
  }

  final SettingsRepository _repository;
  final RecentDocumentService _recentDocumentService;
  final AppEffectController _appEffectController;
  late final StreamSubscription<AppSettings> _subscription;

  Future<void> setTheme(ThemePreference theme) =>
      _save(_repository.current.copyWith(theme: theme));

  Future<void> setOpeningZoom(OpeningZoom openingZoom) =>
      _save(_repository.current.copyWith(openingZoom: openingZoom));

  Future<void> setRememberRecents({required bool remember}) =>
      _save(_repository.current.copyWith(rememberRecents: remember));

  Future<void> clearRecents() async {
    if (state.isClearingRecents) return;
    emit(state.copyWith(isClearingRecents: true));

    final cleared = await _recentDocumentService.clear();

    if (cleared case Failure(:final failure)) {
      _appEffectController.notifyFailure(failure);
    }

    if (isClosed) return;
    emit(state.copyWith(isClearingRecents: false));
  }

  Future<void> _save(AppSettings settings) async {
    final saved = await _repository.save(settings);

    if (saved case Failure(:final failure)) {
      _appEffectController.notifyFailure(failure);
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
