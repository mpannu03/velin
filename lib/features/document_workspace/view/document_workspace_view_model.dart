import 'package:equatable/equatable.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/bloc/bloc.dart';
import 'package:velin/features/document_workspace/models/models.dart';

/// What the workspace shows around the document: the page, zoom, tool,
/// panel and the panels' contents.
class DocumentWorkspaceViewModel extends Equatable {
  const DocumentWorkspaceViewModel({
    required this.currentPage,
    required this.pageCount,
    required this.currentZoom,
    required this.selectedTool,
    required this.selectedPanel,
    required this.capabilities,
    required this.searchState,
    required this.bookmarks,
    required this.annotations,
    required this.dictionaryState,
  });

  /// The view model of a loaded workspace [state] whose engine offers
  /// [capabilities], with [dictionaryState] in the dictionary panel.
  factory DocumentWorkspaceViewModel.fromState(
    DocumentWorkspaceLoaded state, {
    required DocumentEngineCapabilities capabilities,
    required DictionaryState dictionaryState,
  }) {
    return DocumentWorkspaceViewModel(
      currentPage: state.currentPage,
      pageCount: state.pageCount,
      currentZoom: state.currentZoom,
      selectedTool: state.selectedTool,
      selectedPanel: state.selectedPanel,
      capabilities: capabilities,
      searchState: state.searchState,
      bookmarks: state.bookmarks,
      annotations: state.annotations,
      dictionaryState: dictionaryState,
    );
  }

  final int? currentPage;
  final int pageCount;
  final double currentZoom;

  final WorkspaceTool selectedTool;
  final WorkspacePanel? selectedPanel;

  final DocumentEngineCapabilities capabilities;

  final SearchState searchState;
  final List<Bookmark> bookmarks;
  final List<Annotation> annotations;
  final DictionaryState dictionaryState;

  @override
  List<Object?> get props => [
    currentPage,
    pageCount,
    currentZoom,
    selectedTool,
    selectedPanel,
    capabilities,
    searchState,
    bookmarks,
    annotations,
    dictionaryState,
  ];
}
