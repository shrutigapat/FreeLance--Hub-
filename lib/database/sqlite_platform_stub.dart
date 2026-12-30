import 'dart:typed_data';

import 'package:sqlite3/common.dart';

Future<CommonDatabase> openFreelanceHubDatabase() async {
  throw UnsupportedError(
    'FreelanceHub SQLite is configured for the Flutter Web browser target.',
  );
}

Future<void> flushFreelanceHubDatabase() async {}

Future<Uint8List> readFreelanceHubDatabaseFile() async {
  throw UnsupportedError(
    'Exporting the FreelanceHub SQLite file is only supported in Flutter Web.',
  );
}
