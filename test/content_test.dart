import 'package:epopeja_karta/content/pochodzenia_en.dart';
import 'package:epopeja_karta/content/pochodzenia_pl.dart';
import 'package:epopeja_karta/content/postawy_en.dart';
import 'package:epopeja_karta/content/postawy_pl.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('both languages have a rule book text for every table entry', () {
    for (final table in <Map<PochodzenieId, (String, String)>>[
      kPochodzeniaPl,
      kPochodzeniaEn,
    ]) {
      expect(table.keys, unorderedEquals(PochodzenieId.values));
      expect(
        table.values.expand((t) => <String>[t.$1, t.$2]),
        isNot(contains('')),
      );
    }
    for (final table in <Map<PostawaId, (String, String)>>[
      kPostawyPl,
      kPostawyEn,
    ]) {
      expect(table.keys, unorderedEquals(PostawaId.values));
      expect(
        table.values.expand((t) => <String>[t.$1, t.$2]),
        isNot(contains('')),
      );
    }
  });
}
