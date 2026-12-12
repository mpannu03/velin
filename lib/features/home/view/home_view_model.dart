import 'package:equatable/equatable.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/bloc/bloc.dart';

/// What the home screen shows: the recent documents and whether one is
/// being opened.
class HomeViewModel extends Equatable {
  const HomeViewModel({required this.recentDocuments, this.isOpening = false});

  /// The view model of [state].
  factory HomeViewModel.fromState(HomeState state) {
    return HomeViewModel(
      recentDocuments: state.recentDocuments,
      isOpening: state.isOpening,
    );
  }

  final List<RecentDocument> recentDocuments;
  final bool isOpening;

  @override
  List<Object?> get props => [recentDocuments, isOpening];
}
