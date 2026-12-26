import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';

/// What every tool screen can do, next to its own actions. A tool's
/// `*Actions` class extends this.
///
/// Actions are created once per page, not on every rebuild, so they carry
/// no state: what the screen shows comes from its ViewModel.
abstract class ToolActions {
  const ToolActions({required this.task, required this.onBack});

  /// Progress and cancellation of the tool's running task, for the action
  /// bar. The same object for the page's whole life; it stays out of the
  /// ViewModel because progress can tick many times per second.
  final ToolTaskHandle task;

  /// Leaves the tool.
  final VoidCallback onBack;
}
