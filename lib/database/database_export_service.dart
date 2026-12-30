import 'database_export_download_stub.dart'
    if (dart.library.js_interop) 'database_export_download_web.dart'
    as download;
import 'database_helper.dart';

class DatabaseExportService {
  const DatabaseExportService._();

  static Future<void> exportDatabase() async {
    final bytes = await DatabaseHelper.instance.exportDatabaseBytes();
    await download.downloadDatabaseFile(bytes, 'freelancehub.db');
  }
}
