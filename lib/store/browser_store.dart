import 'package:epopeja_karta/store/character_store.dart';
import 'package:web/web.dart';

/// Postacie w `localStorage`, czyli tylko w tej przeglądarce.
class BrowserStore implements CharacterStore {
  /// Tworzy magazyn tej strony.
  const BrowserStore();

  static const String _key = 'epopeja_karta/characters.json';

  @override
  String? read() => window.localStorage.getItem(_key);

  @override
  void write(String text) => window.localStorage.setItem(_key, text);
}

/// Magazyn tej platformy.
Future<CharacterStore> openStore() async => const BrowserStore();
