import 'dart:io';
import 'dart:math';

import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/store/file_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Creates a fresh [AppState] in a scratch directory with one character
/// named [name] already added, returning the state and the character id.
/// The scratch directory is removed automatically after the test.
Future<(AppState, String)> freshState({
  String name = 'Test',
  Random? random,
}) async {
  final dir = Directory.systemTemp.createTempSync('epopeja_test_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final state = AppState(
    store: FileStore(dir),
    random: random,
    clock: tickingClock(DateTime(2026, 8, 3, 12)),
  );
  final c = await state.addCharacter(name);
  return (state, c.id);
}
