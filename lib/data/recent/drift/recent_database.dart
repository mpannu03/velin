import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';
import 'package:velin/core/document/document.dart';

import 'package:velin/data/recent/drift/recent_documents_table.dart';

part 'recent_database.g.dart';

@DriftDatabase(tables: [RecentDocumentsTable])
class RecentDatabase extends _$RecentDatabase {
  RecentDatabase()
    : super(
        driftDatabase(
          name: 'velin',
          native: const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
          ),
        ),
      );

  /// A database on [e], e.g. `NativeDatabase.memory()` in tests.
  @visibleForTesting
  RecentDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;
}
