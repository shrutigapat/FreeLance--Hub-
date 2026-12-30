import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:path/path.dart' as paths;
import 'package:sqlite3/wasm.dart';
import 'package:web/web.dart' as web;

WasmSqlite3? _sqlite;
IndexedDbFileSystem? _fileSystem;

Future<CommonDatabase> openFreelanceHubDatabase() async {
  final wasmUri = Uri.base.resolve(paths.url.join('sqlite3.wasm'));
  _sqlite = await WasmSqlite3.loadFromUrl(wasmUri);
  _fileSystem = await IndexedDbFileSystem.open(
    dbName: 'freelancehub_sqlite_files',
  );
  _sqlite!.registerVirtualFileSystem(_fileSystem!, makeDefault: true);
  return _sqlite!.open('freelancehub.db');
}

Future<void> flushFreelanceHubDatabase() async {
  await _fileSystem?.flush();
}

Future<Uint8List> readFreelanceHubDatabaseFile() async {
  await flushFreelanceHubDatabase();

  final openRequest = web.window.indexedDB.open('freelancehub_sqlite_files', 1);
  final idb = await _awaitRequest<web.IDBDatabase>(openRequest);
  try {
    final files = idb
        .transaction('files'.toJS, 'readonly')
        .objectStore('files');
    final fileIdValue = await _awaitRequest(
      files.index('fileName').getKey('/freelancehub.db'.toJS),
    );
    if (fileIdValue == null) {
      throw StateError('The SQLite database file was not found in IndexedDB.');
    }

    final fileId = (fileIdValue as JSNumber).toDartInt;
    final metadataStore = idb
        .transaction('files'.toJS, 'readonly')
        .objectStore('files');
    final metadataValue = await _awaitRequest(metadataStore.get(fileId.toJS));
    if (metadataValue == null) {
      throw StateError('SQLite database metadata is missing from IndexedDB.');
    }
    final length = (metadataValue as JSObject)
        .getProperty<JSNumber>('length'.toJS)
        .toDartInt;
    if (length <= 0) {
      throw StateError('The SQLite database file is empty.');
    }

    final keyRange = web.IDBKeyRange.bound(
      [fileId.toJS, 0.toJS].toJS,
      [fileId.toJS, 9007199254740992.toJS].toJS,
    );
    final blocks = idb
        .transaction('blocks'.toJS, 'readonly')
        .objectStore('blocks');
    final keysFuture = _awaitRequest(blocks.getAllKeys(keyRange));
    final valuesFuture = _awaitRequest(blocks.getAll(keyRange));
    final results = await Future.wait([keysFuture, valuesFuture]);
    final keysValue = results[0];
    final valuesValue = results[1];
    final keys = (keysValue as JSArray).toDart;
    final values = (valuesValue as JSArray).toDart;
    if (keys.length != values.length) {
      throw StateError('SQLite database block metadata is inconsistent.');
    }

    final bytes = Uint8List(length);
    for (var index = 0; index < keys.length; index++) {
      final key = (keys[index] as JSArray).toDart;
      final offset = (key[1] as JSNumber).toDartInt;
      final value = values[index]!;
      final block = value.instanceOfString('Blob')
          ? (await (value as web.Blob).arrayBuffer().toDart).toDart
          : (value as JSArrayBuffer).toDart;
      final blockBytes = block.asUint8List();
      if (offset < 0 || offset >= length) {
        throw StateError('SQLite database contains an invalid block offset.');
      }
      final copyLength = blockBytes.length < length - offset
          ? blockBytes.length
          : length - offset;
      bytes.setRange(offset, offset + copyLength, blockBytes);
    }

    return bytes;
  } finally {
    idb.close();
  }
}

Future<T> _awaitRequest<T extends JSAny?>(web.IDBRequest request) {
  final completer = Completer<T>();
  request.onsuccess = ((web.Event _) {
    completer.complete(request.result as T);
  }).toJS;
  request.onerror = ((web.Event _) {
    completer.completeError(
      StateError(request.error?.message ?? 'IndexedDB read failed.'),
    );
  }).toJS;
  return completer.future;
}
