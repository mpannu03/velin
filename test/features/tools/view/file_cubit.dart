import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';

/// A cubit for the ToolBlocPage tests that shows the file it started with.
class FileCubit extends Cubit<String> implements ToolFileInput {
  FileCubit() : super('');

  @override
  void openFile(String filePath) => emit(filePath);
}
