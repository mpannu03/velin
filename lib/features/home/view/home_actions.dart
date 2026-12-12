import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/features/home/bloc/bloc.dart';
import 'package:velin/features/tools/tools.dart';

/// Signature for loading a cached cover image for a recent document.
/// Provided by the smart layer so dumb widgets never touch repositories.
typedef RecentThumbnailLoader = Future<File?> Function(String path);

/// What the user can do on the home screen.
class HomeActions {
  const HomeActions({
    required this.onRecentDocumentSelected,
    required this.onOpenDocument,
    required this.onBrowseTools,
    required this.onToolSelected,
    required this.thumbnailLoader,
  });

  /// The actions that send their events to [bloc], move to another screen
  /// with [navigate] and load covers from [thumbnails].
  factory HomeActions.of(
    HomeBloc bloc, {
    required ValueChanged<String> navigate,
    required ThumbnailRepository thumbnails,
  }) {
    return HomeActions(
      onRecentDocumentSelected: (document) {
        bloc.add(HomeRecentDocumentSelected(document));
      },
      onOpenDocument: () => bloc.add(const HomeOpenRequested()),
      onBrowseTools: () => navigate('/tools'),
      onToolSelected: (tool) => navigate(tool.route),
      thumbnailLoader: (path) async {
        final result = await thumbnails.get(path);
        return switch (result) {
          Success(:final data) => data,
          Failure() => null,
        };
      },
    );
  }

  final ValueChanged<RecentDocument> onRecentDocumentSelected;
  final VoidCallback onOpenDocument;
  final VoidCallback onBrowseTools;
  final ValueChanged<ToolDefinition> onToolSelected;
  final RecentThumbnailLoader thumbnailLoader;
}
