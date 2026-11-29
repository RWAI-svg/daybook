import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

QueryExecutor openFileExecutor(File file) =>
    LazyDatabase(() async => NativeDatabase.createInBackground(file));

QueryExecutor openAppExecutor(Future<File> Function() locate) =>
    LazyDatabase(() async => NativeDatabase.createInBackground(await locate()));
