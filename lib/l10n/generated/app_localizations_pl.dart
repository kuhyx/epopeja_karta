// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Epopeja — Karta Postaci';

  @override
  String get charactersEmpty => 'Brak postaci. Dodaj pierwszą.';

  @override
  String get addCharacter => 'Dodaj postać';

  @override
  String get unnamed => 'Bez imienia';

  @override
  String get deleteCharacterTitle => 'Usunąć postać?';

  @override
  String get cancel => 'Anuluj';

  @override
  String get save => 'Zapisz';

  @override
  String get delete => 'Usuń';

  @override
  String get ok => 'OK';

  @override
  String get undoTooltip => 'Cofnij';

  @override
  String get redoTooltip => 'Ponów';

  @override
  String get historyTooltip => 'Historia';

  @override
  String get tooltip_history => 'Historia';

  @override
  String get tooltip_restore => 'Przywróć';

  @override
  String get tooltip_roll => 'Rzut';

  @override
  String get tooltip_firearm => 'Palna';

  @override
  String get tooltip_keep => 'Zachowaj';

  @override
  String get tooltip_weaken => 'Osłab';

  @override
  String get historyTitle => 'Historia zmian';

  @override
  String get restore => 'Przywróć';

  @override
  String get printTooltip => 'Drukuj kartę';

  @override
  String get printFailed => 'Nie udało się otworzyć wydruku.';

  @override
  String get sekcjaStany => 'Stany';

  @override
  String get sekcjaEkwipunek => 'Ekwipunek';

  @override
  String get sekcjaUslugi => 'Usługi';

  @override
  String get sekcjaRomanse => 'Romanse';

  @override
  String get sekcjaNotatki => 'Notatki';

  @override
  String get imie => 'Imię';

  @override
  String get pochodzenie => 'Pochodzenie';

  @override
  String get postawa => 'Postawa';

  @override
  String get pozaSlotami => 'Poza slotami';

  @override
  String get poleCialo => 'Ciało';

  @override
  String get poleRozum => 'Rozum';

  @override
  String get poleWola => 'Wola';

  @override
  String get poleFama => 'Fama';

  @override
  String get poleOchr => 'OCHR';

  @override
  String get poleOchrMax => 'OCHR maks.';

  @override
  String get poleWiarygodnosc => 'Wiarygodność';

  @override
  String get polePP => 'PP';

  @override
  String get skrotWiarygodnosc => 'WG';

  @override
  String get koscPrefiks => 'k';

  @override
  String get testWG => 'Test Wiarygodności';

  @override
  String get wzajemnosc => 'Wzajemność';

  @override
  String get stanZmeczenie => 'Zmęczenie (Ciało)';

  @override
  String get stanRozkojarzenie => 'Rozkojarzenie (Rozum)';

  @override
  String get stanPoruszenie => 'Poruszenie (Wola)';

  @override
  String get okresWachta => 'wachta';

  @override
  String get okresDzien => 'dzień';

  @override
  String get okresTydzien => 'tydzień';

  @override
  String get okresStala => 'stała';

  @override
  String get uczucieZainteresowanie => 'Zainteresowanie (k10)';

  @override
  String get uczucieZauroczenie => 'Zauroczenie (k8)';

  @override
  String get uczucieZakochanie => 'Zakochanie (k6)';

  @override
  String get uczucieObsesja => 'Obsesja (k4)';

  @override
  String get obiektObojetny => 'Obojętny';

  @override
  String get obiektZainteresowanie => 'Zainteresowanie';

  @override
  String get obiektZauroczenie => 'Zauroczenie';

  @override
  String get obiektZakochanie => 'Zakochanie';

  @override
  String get obiektObsesja => 'Obsesja';

  @override
  String occupiedPoints(Object x) {
    return 'Zajęte punkty: $x';
  }

  @override
  String get brak => 'brak';

  @override
  String get pustySlot => '— puste —';

  @override
  String get addUsluga => 'Dodaj usługę';

  @override
  String get uslugaNazwa => 'Nazwa';

  @override
  String get uslugaKoszt => 'Koszt';

  @override
  String get uslugaOkres => 'Okres';

  @override
  String get addRomans => 'Dodaj romans';

  @override
  String get romansObiekt => 'Obiekt Uczuć';

  @override
  String get rollFeeling => 'Rzut kością uczucia';

  @override
  String get efektBrak => 'Bez efektu';

  @override
  String get efektPoglebienie => 'Uczucie pogłębia się o jeden stopień';

  @override
  String get efektJasnosc => 'Jasność Umysłu!';

  @override
  String get efektFrenezja =>
      'Wynik 1 przy Obsesji — Tabela Frenezji (Wieszcz)!';

  @override
  String get jasnoscKeep => 'Zachowaj';

  @override
  String get jasnoscWeaken => 'Osłab (+1 PP)';

  @override
  String get koscObrazen => 'Kość obrażeń';

  @override
  String get nieBron => 'Nie broń';

  @override
  String get bronPalna => 'Broń palna';

  @override
  String get rzutObrazen => 'Rzut na obrażenia';

  @override
  String get wlasne => 'Własne…';

  @override
  String get wlasneWpisz => 'Wpisz własne';

  @override
  String get pasujeDoPostaci => 'pasuje do tej postaci';

  @override
  String get histCreated => 'Utworzono postać';

  @override
  String get wyborZachowanie => 'uczucie zachowane';

  @override
  String get wyborOslabienie => 'uczucie osłabione (+1 PP)';

  @override
  String get wyborZakonczenie => 'romans zakończony (+1 PP)';

  @override
  String get histNieznana => 'Zmiana zapisana przez nowszą wersję aplikacji';

  @override
  String get pochNazwaSuchotnik => 'Suchotnik';

  @override
  String get pochOpisSuchotnik =>
      'leczenie choroby pochłonęło cały majątek rodziny, a większość życia spędził w łóżku z książkami dziwnych autorów — ludowe klechdy, historia, ezoteryka i filozofia — poznał je wszystkie';

  @override
  String get pochNazwaUtracjusz => 'Utracjusz';

  @override
  String get pochOpisUtracjusz =>
      'przepuścił małą fortunę w trakcie hucznych zabaw i dalekich podróży — wiele widział i poznał, ale kieszenie ma już zupełnie puste';

  @override
  String get pochNazwaPlebejusz => 'Plebejusz';

  @override
  String get pochOpisPlebejusz =>
      'niewiele znaczy w świecie stanowych podziałów, ale zna wartość ciężkiej pracy i trudy, których panowie nie kosztowali';

  @override
  String get pochNazwaWloczega => 'Włóczęga';

  @override
  String get pochOpisWloczega =>
      'niespokojny duch, który nigdzie nie potrafi zagrzać miejsca, jednak umie zadbać o siebie i poradzić sobie w trudnych warunkach';

  @override
  String get pochNazwaInfamis => 'Infamis';

  @override
  String get pochOpisInfamis =>
      'zhańbił rodzinę niegodnym przestępstwem — dominujący i przekonujący, wprawny w walce';

  @override
  String get pochNazwaZeslaniec => 'Zesłaniec';

  @override
  String get pochOpisZeslaniec =>
      'powrócił z dalekiego kraju, który zostawił go z niczym, lecz zahartował jego ciało';

  @override
  String get pochNazwaPoeta => 'Poeta';

  @override
  String get pochOpisPoeta =>
      'młody romantyk, zaczytywał się poematami uznanych twórców, teraz wyruszył szukać inspiracji do własnej twórczości';

  @override
  String get pochNazwaStudent => 'Student';

  @override
  String get pochOpisStudent =>
      'dopiero zaczyna zgłębiać nauki, zarówno te nudne jak i te, które mogą zmienić jego życie — ciekawski i oczytany';

  @override
  String get pochNazwaBuchalter => 'Buchalter';

  @override
  String get pochOpisBuchalter =>
      'nisko postawiony pracownik zajmujący się sprawami bogatszych od niego — spostrzegawczy matematyk, księgowy i analityk';

  @override
  String get pochNazwaOgrodnik => 'Ogrodnik';

  @override
  String get pochOpisOgrodnik =>
      'wie niejedno o roślinach oraz zarazach, które je męczą — ciężka praca mu nie obca';

  @override
  String get pochNazwaRobotnik => 'Robotnik';

  @override
  String get pochOpisRobotnik =>
      'typowy pracownik najemny, mimo braku wykształcenia próbował już niejednego fachu — wytrzymały i zaradny';

  @override
  String get pochNazwaDysydent => 'Dysydent';

  @override
  String get pochOpisDysydent =>
      'rozsadnik niepopularnych idei, obeznany w sztuce pozostawania niedostrzeżonym, nigdy nie zagrzał zbyt długo jednego miejsca';

  @override
  String get pochNazwaBajarz => 'Bajarz';

  @override
  String get pochOpisBajarz =>
      'wędrowny opowiadacz przedziwnych, zebranych po opłotkach historii — rozpoznawany, choć nie zawsze lubiany';

  @override
  String get pochNazwaDziennikarz => 'Dziennikarz';

  @override
  String get pochOpisDziennikarz =>
      'ciekawy świata i napotykanych osób, ma dryg do wyciągania z ludzi informacji';

  @override
  String get pochNazwaPocztylion => 'Pocztylion';

  @override
  String get pochOpisPocztylion =>
      'zaufany doręczyciel cennych przesyłek, obeznany z drogą, zwierzętami i ludźmi';

  @override
  String get pochNazwaEtnograf => 'Etnograf';

  @override
  String get pochOpisEtnograf =>
      'podróżnik badający zwyczaje prostego ludu — przekonujący i ciekawy ludzi, z którymi ma dobry kontakt';

  @override
  String get pochNazwaPracownikFabryczny => 'Pracownik fabryczny';

  @override
  String get pochOpisPracownikFabryczny =>
      'przyuczony do fachu operator maszyn, przyzwyczajony do długiej pracy, ma krzepę i trochę praktycznej wiedzy';

  @override
  String get pochNazwaKomiwojazer => 'Komiwojażer';

  @override
  String get pochOpisKomiwojazer =>
      'sprzedawca niezwykłych specyfików oraz wiadomości, o ciętym języku i sprawnym rozumie';

  @override
  String get pochNazwaUrzednik => 'Urzędnik';

  @override
  String get pochOpisUrzednik =>
      'z konieczności uważny, zwracający uwagę na szczegóły i potrafiący się zachować wobec osób postawionych wyżej w hierarchii';

  @override
  String get pochNazwaGuwerner => 'Guwerner';

  @override
  String get pochOpisGuwerner =>
      'wykształcony i obyty, potrafi zainteresować słuchaczy i wymóc posłuch — przynajmniej wśród młodszych';

  @override
  String get pochNazwaLowczy => 'Łowczy';

  @override
  String get pochOpisLowczy =>
      'opiekun leśnych ostępów i zwierzyny, żyje w harmonii między światem ludzi a krainą zwierząt — wprawny strzelec, zorientowany w terenie, zna sztukę przetrwania';

  @override
  String get pochNazwaKupiecKorzenny => 'Kupiec korzenny';

  @override
  String get pochOpisKupiecKorzenny =>
      'dostawca niezwykłych przypraw z dalekich Kolonii — specjalista od negocjacji, księgowości i interesów';

  @override
  String get pochNazwaSzarak => 'Szarak';

  @override
  String get pochOpisSzarak =>
      'pozbawiony majątku szlachcic, o rozpoznawalnym nazwisku i nieskalanym honorze, wprawny w bitce i dawnych historiach';

  @override
  String get pochNazwaZolnierz => 'Żołnierz';

  @override
  String get pochOpisZolnierz =>
      'kręgosłup nowoczesnej armii, zdyscyplinowany, silny i nieugięty';

  @override
  String get pochNazwaDuchowny => 'Duchowny';

  @override
  String get pochOpisDuchowny =>
      'wykształcony w teologii i świętych księgach, większość życia spędził na obrzeżach społeczeństwa, ale widok duchownego stroju budzi u innych zaufanie';

  @override
  String get pochNazwaPrawnik => 'Prawnik';

  @override
  String get pochOpisPrawnik =>
      'wprawny palestrant, specjalista od retoryki, jurydycznych tajemnic oraz preparowania dokumentów';

  @override
  String get pochNazwaAmant => 'Amant';

  @override
  String get pochOpisAmant =>
      'uwiódł nie jedną, zyskał od niej trochę majątku i wyruszył omamić kolejne';

  @override
  String get pochNazwaPrzemyslowiec => 'Przemysłowiec';

  @override
  String get pochOpisPrzemyslowiec =>
      'zarządzał brygadą pracowników w fabryce, przyzwyczajony do posłuchu, wprawny organizator';

  @override
  String get pochNazwaPlenipotent => 'Plenipotent';

  @override
  String get pochOpisPlenipotent =>
      'zarządca dóbr rolnych, rozeznany i obeznany w finansach, nie unikający jednak fizycznej pracy';

  @override
  String get pochNazwaSzlachcic => 'Szlachcic';

  @override
  String get pochOpisSzlachcic =>
      'dobrze urodzony i wykształcony przedstawiciel odwiecznej elity';

  @override
  String get pochNazwaUczony => 'Uczony';

  @override
  String get pochOpisUczony =>
      'specjalista od skomplikowanych dziedzin wiedzy, oczytany teoretyk';

  @override
  String get pochNazwaLekarz => 'Lekarz';

  @override
  String get pochOpisLekarz =>
      'znawca nowoczesnych sztuk, anatomii, farmacji i biologii';

  @override
  String get pochNazwaDziedzic => 'Dziedzic';

  @override
  String get pochOpisDziedzic =>
      'dobrze sytuowany właściciel majątku — obeznany w dworskich rozrywkach, polityce i retoryce';

  @override
  String get pochNazwaPolityk => 'Polityk';

  @override
  String get pochOpisPolityk =>
      'ambitny człowiek, wchodzący do wielkiej gry, przebiegły, bezwzględny i szanowany';

  @override
  String get pochNazwaOficer => 'Oficer';

  @override
  String get pochOpisOficer =>
      'ozdoba rodziny, adept królewskich akademii — sprawny żołnierz i wytrawny taktyk';

  @override
  String get pochNazwaFuksiarz => 'Fuksiarz';

  @override
  String get pochOpisFuksiarz =>
      'los jak dotąd zawsze się do niego uśmiechał, zaś z takim szczęściem ciężko nie być ciekawym świata';

  @override
  String get postawaNazwaNieszczesliwieZakochany => 'Nieszczęśliwie zakochany';

  @override
  String get postawaPytanieNieszczesliwieZakochany =>
      'ile jest gotów poświęcić dla miłości?';

  @override
  String get postawaNazwaSpragnionyCzynu => 'Spragniony czynu';

  @override
  String get postawaPytanieSpragnionyCzynu =>
      'czego szuka w wielkich dziełach?';

  @override
  String get postawaNazwaUfnyOpatrznosci => 'Ufny Opatrzności';

  @override
  String get postawaPytanieUfnyOpatrznosci =>
      'jak daleko posunie się w swoim zaufaniu?';

  @override
  String get postawaNazwaZdystansowanyTworca => 'Zdystansowany twórca';

  @override
  String get postawaPytanieZdystansowanyTworca =>
      'czemu ucieka od swego dzieła?';

  @override
  String get postawaNazwaOdkrywcaNieznanego => 'Odkrywca nieznanego';

  @override
  String get postawaPytanieOdkrywcaNieznanego =>
      'dlaczego interesuje go świat?';

  @override
  String get postawaNazwaZbiegZPrzeszlosci => 'Zbieg z przeszłości';

  @override
  String get postawaPytanieZbiegZPrzeszlosci => 'co zmusiło go do ucieczki?';

  @override
  String get postawaNazwaOdkrywcaTradycji => 'Odkrywca tradycji';

  @override
  String get postawaPytanieOdkrywcaTradycji =>
      'dlaczego ceni związek z historią?';

  @override
  String get postawaNazwaEzoteryk => 'Ezoteryk';

  @override
  String get postawaPytanieEzoteryk =>
      'jakich tajemnic poszukuje w innym świecie?';

  @override
  String get postawaNazwaBadaczNatury => 'Badacz natury';

  @override
  String get postawaPytanieBadaczNatury =>
      'jakie niepokoje kryje pośród przyrody?';

  @override
  String get postawaNazwaDandys => 'Dandys';

  @override
  String get postawaPytanieDandys => 'co ukrywa za piękną powierzchownością?';

  @override
  String get postawaNazwaMedium => 'Medium';

  @override
  String get postawaPytanieMedium => 'dlaczego duchy się z nim kontaktują?';

  @override
  String get postawaNazwaZatrwozonyObserwator => 'Zatrwożony obserwator';

  @override
  String get postawaPytanieZatrwozonyObserwator => 'co w świecie go przeraża?';
}
