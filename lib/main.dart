import 'dart:io';

import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Application entry point: loads persisted characters, then runs the app.
///
/// Karty trzymamy w katalogu *support*, nie *documents*: to prywatny stan
/// aplikacji, a nie plik, który użytkownik otwiera sam. Na Linuksie ma to
/// jeszcze jeden skutek — `documents` wymaga `xdg-user-dirs`, którego nie
/// musi być na maszynie, i wtedy start kończy się
/// `MissingPlatformDirectoryException`; `support` schodzi do `XDG_DATA_HOME`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final support = await getApplicationSupportDirectory();
  final state = AppState(dir: Directory(support.path));
  await state.load();
  runApp(EpopejaApp(state: state));
}
