import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/store/file_store.dart'
    if (dart.library.js_interop) 'package:epopeja_karta/store/browser_store.dart';
import 'package:material_ui/material_ui.dart';

/// Application entry point: loads persisted characters, then runs the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(store: await openStore());
  await state.load();
  runApp(EpopejaApp(state: state));
}
