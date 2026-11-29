import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

QueryExecutor openFileExecutor(File file) =>
    throw UnsupportedError('Database files are not available in the browser');

/// In memory: the browser build starts fresh on every load.
QueryExecutor openAppExecutor(Future<File> Function() locate) =>
    LazyDatabase(() async {
      final sqlite = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
      sqlite.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
      return WasmDatabase.inMemory(sqlite);
    });
