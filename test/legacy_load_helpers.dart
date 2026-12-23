import 'dart:io';

import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/store/file_store.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppState> loadFrom(String json) async {
  final dir = Directory.systemTemp.createTempSync('epopeja_legacy');
  addTearDown(() => dir.deleteSync(recursive: true));
  File('${dir.path}/characters.json').writeAsStringSync(json);
  final state = AppState(store: FileStore(dir));
  await state.load();
  return state;
}
