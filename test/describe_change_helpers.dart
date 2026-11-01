import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';

const Character snapFixture = Character(id: 'c1', name: 'Test');

Wersja wersja(ChangeType typ, Map<String, String> args) => Wersja(
  czas: DateTime(2026, 8, 3, 12),
  typ: typ,
  args: args,
  snapshot: snapFixture,
);
