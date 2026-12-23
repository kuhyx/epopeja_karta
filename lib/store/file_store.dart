import 'dart:io';

import 'package:epopeja_karta/store/character_store.dart';
import 'package:path_provider/path_provider.dart';

/// Postacie w pliku `characters.json` w katalogu [dir].
class FileStore implements CharacterStore {
  /// Tworzy magazyn w istniejącym katalogu [dir].
  const FileStore(this.dir);

  /// Katalog z plikiem.
  final Directory dir;

  File get _file => File('${dir.path}/characters.json');

  @override
  String? read() => _file.existsSync() ? _file.readAsStringSync() : null;

  @override
  void write(String text) => _file.writeAsStringSync(text);
}

/// Magazyn tej platformy.
///
/// Karty trzymamy w katalogu *support*, nie *documents*: to prywatny stan
/// aplikacji, a nie plik, który użytkownik otwiera sam. Na Linuksie ma to
/// jeszcze jeden skutek — `documents` wymaga `xdg-user-dirs`, którego nie
/// musi być na maszynie, i wtedy start kończy się
/// `MissingPlatformDirectoryException`; `support` schodzi do `XDG_DATA_HOME`.
Future<CharacterStore> openStore() async =>
    FileStore(await getApplicationSupportDirectory());
