import 'package:epopeja_karta/models/character_enums.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Jeden z czterech slotów istotnych przedmiotów.
///
/// Zgodnie ze starterem (s. 19) broń zajmuje slot ekwipunku, więc kość
/// obrażeń jest atrybutem slotu, a nie osobną listą.
@immutable
class EkwipunekSlot {
  /// Creates a slot holding [nazwa], optionally a weapon dealing [kosc].
  /// An item with [pancerz] above 0 is armour.
  const EkwipunekSlot({
    this.nazwa = '',
    this.kosc,
    this.palna = false,
    this.pancerz = 0,
  });

  /// Restores a slot from JSON.
  ///
  /// Accepts the pre-weapons shape, where each slot was a bare string, so
  /// existing saves (including every history snapshot) keep loading.
  factory EkwipunekSlot.fromJson(Object? json) {
    if (json is String) return EkwipunekSlot(nazwa: json);
    if (json is! Map<String, Object?>) return const EkwipunekSlot();
    return EkwipunekSlot(
      nazwa: json['nazwa'] as String? ?? '',
      kosc: enumByName(KoscBroni.values, json['kosc']),
      palna: json['palna'] as bool? ?? false,
      pancerz: json['pancerz'] as int? ?? 0,
    );
  }

  /// Nazwa przedmiotu; puste = wolny slot.
  final String nazwa;

  /// Kość obrażeń, gdy przedmiot jest bronią.
  final KoscBroni? kosc;

  /// Broń palna — przy niskim wyniku nie zadaje obrażeń (stan broni).
  final bool palna;

  /// Największa wartość Pancerza, jaką da się ustawić.
  static const int maxPancerz = 6;

  /// Wartość Pancerza: o tyle mniejszy jest rzut na obrażenia (s. 22).
  /// 0 = przedmiot nie jest pancerzem.
  final int pancerz;

  /// Czy slot jest pusty.
  bool get pusty => nazwa.isEmpty;

  /// Czy slot zawiera broń z kością obrażeń.
  bool get bron => kosc != null;

  /// Returns a copy with the given fields replaced; [kosc] is cleared when
  /// [usunKosc] is set, since `null` alone cannot express "remove".
  EkwipunekSlot copyWith({
    String? nazwa,
    KoscBroni? kosc,
    bool? palna,
    bool usunKosc = false,
    int? pancerz,
  }) => EkwipunekSlot(
    nazwa: nazwa ?? this.nazwa,
    kosc: usunKosc ? null : (kosc ?? this.kosc),
    palna: palna ?? this.palna,
    pancerz: pancerz ?? this.pancerz,
  );

  /// Serialises this slot to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'nazwa': nazwa,
    'kosc': kosc?.name,
    'palna': palna,
    'pancerz': pancerz,
  };

  /// Slots compare by value: the sheet rebuilds them constantly and the
  /// "did anything change?" guards would otherwise always fire.
  @override
  bool operator ==(Object other) =>
      other is EkwipunekSlot &&
      other.nazwa == nazwa &&
      other.kosc == kosc &&
      other.palna == palna &&
      other.pancerz == pancerz;

  @override
  int get hashCode => Object.hash(nazwa, kosc, palna, pancerz);
}

/// Usługa, przedmiot lub Pomocnik zajmujący punkty Wiarygodności.
class Usluga {
  /// Creates a service occupying [koszt] points of Wiarygodność.
  const Usluga({
    required this.id,
    required this.nazwa,
    required this.koszt,
    required this.okres,
  });

  /// Restores a service from its JSON map.
  factory Usluga.fromJson(Map<String, Object?> json) => Usluga(
    id: json['id'] as String? ?? '',
    nazwa: json['nazwa'] as String? ?? '',
    koszt: json['koszt'] as int? ?? 1,
    okres: enumByName(OkresUslugi.values, json['okres']) ?? OkresUslugi.tydzien,
  );

  /// Stable identifier.
  final String id;

  /// Nazwa usługi, np. „Koń”.
  final String nazwa;

  /// Zajmowane punkty Wiarygodności.
  final int koszt;

  /// Okres, po którym wykonuje się Test Wiarygodności.
  final OkresUslugi okres;

  /// Serialises this service to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nazwa': nazwa,
    'koszt': koszt,
    'okres': okres.name,
  };
}

/// Relacja romantyczna między BG a Obiektem Uczuć.
class Romans {
  /// Creates a romance towards [obiekt].
  const Romans({
    required this.id,
    required this.obiekt,
    required this.uczucieBG,
    this.uczucieObiektu = UczucieObiektu.obojetny,
  });

  /// Restores a romance from its JSON map.
  factory Romans.fromJson(Map<String, Object?> json) => Romans(
    id: json['id'] as String? ?? '',
    obiekt: json['obiekt'] as String? ?? '',
    uczucieBG:
        enumByName(Uczucie.values, json['uczucieBG']) ??
        Uczucie.zainteresowanie,
    uczucieObiektu:
        enumByName(UczucieObiektu.values, json['uczucieObiektu']) ??
        UczucieObiektu.obojetny,
  );

  /// Stable identifier.
  final String id;

  /// Imię lub opis Obiektu Uczuć.
  final String obiekt;

  /// Stopień uczucia BG.
  final Uczucie uczucieBG;

  /// Stopień uczucia Obiektu.
  final UczucieObiektu uczucieObiektu;

  /// Wzajemność: oba uczucia na tym samym stopniu.
  bool get wzajemnosc => uczucieObiektu.index == uczucieBG.index + 1;

  /// Returns a copy with the given fields replaced.
  Romans copyWith({Uczucie? uczucieBG, UczucieObiektu? uczucieObiektu}) =>
      Romans(
        id: id,
        obiekt: obiekt,
        uczucieBG: uczucieBG ?? this.uczucieBG,
        uczucieObiektu: uczucieObiektu ?? this.uczucieObiektu,
      );

  /// Serialises this romance to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'obiekt': obiekt,
    'uczucieBG': uczucieBG.name,
    'uczucieObiektu': uczucieObiektu.name,
  };
}
