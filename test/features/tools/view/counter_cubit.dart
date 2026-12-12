import 'package:flutter_bloc/flutter_bloc.dart';

/// A cubit for the ToolBlocPage tests: a count, which the test's view
/// model shows, and a note, which it ignores.
class CounterCubit extends Cubit<(int, String)> {
  CounterCubit() : super((0, 'a'));

  void setCount(int count) => emit((count, state.$2));
  void setNote(String note) => emit((state.$1, note));
}
