import 'package:epopeja_karta/models/rulebook.dart';

/// Rule book: name and description of each Pochodzenie, in Polish.
const Map<PochodzenieId, (String, String)>
kPochodzeniaPl = <PochodzenieId, (String, String)>{
  PochodzenieId.suchotnik: (
    'Suchotnik',
    'leczenie choroby pochłonęło cały majątek rodziny, a większość życia spędził w łóżku z książkami dziwnych autorów — ludowe klechdy, historia, ezoteryka i filozofia — poznał je wszystkie',
  ),
  PochodzenieId.utracjusz: (
    'Utracjusz',
    'przepuścił małą fortunę w trakcie hucznych zabaw i dalekich podróży — wiele widział i poznał, ale kieszenie ma już zupełnie puste',
  ),
  PochodzenieId.plebejusz: (
    'Plebejusz',
    'niewiele znaczy w świecie stanowych podziałów, ale zna wartość ciężkiej pracy i trudy, których panowie nie kosztowali',
  ),
  PochodzenieId.wloczega: (
    'Włóczęga',
    'niespokojny duch, który nigdzie nie potrafi zagrzać miejsca, jednak umie zadbać o siebie i poradzić sobie w trudnych warunkach',
  ),
  PochodzenieId.infamis: (
    'Infamis',
    'zhańbił rodzinę niegodnym przestępstwem — dominujący i przekonujący, wprawny w walce',
  ),
  PochodzenieId.zeslaniec: (
    'Zesłaniec',
    'powrócił z dalekiego kraju, który zostawił go z niczym, lecz zahartował jego ciało',
  ),
  PochodzenieId.poeta: (
    'Poeta',
    'młody romantyk, zaczytywał się poematami uznanych twórców, teraz wyruszył szukać inspiracji do własnej twórczości',
  ),
  PochodzenieId.student: (
    'Student',
    'dopiero zaczyna zgłębiać nauki, zarówno te nudne jak i te, które mogą zmienić jego życie — ciekawski i oczytany',
  ),
  PochodzenieId.buchalter: (
    'Buchalter',
    'nisko postawiony pracownik zajmujący się sprawami bogatszych od niego — spostrzegawczy matematyk, księgowy i analityk',
  ),
  PochodzenieId.ogrodnik: (
    'Ogrodnik',
    'wie niejedno o roślinach oraz zarazach, które je męczą — ciężka praca mu nie obca',
  ),
  PochodzenieId.robotnik: (
    'Robotnik',
    'typowy pracownik najemny, mimo braku wykształcenia próbował już niejednego fachu — wytrzymały i zaradny',
  ),
  PochodzenieId.dysydent: (
    'Dysydent',
    'rozsadnik niepopularnych idei, obeznany w sztuce pozostawania niedostrzeżonym, nigdy nie zagrzał zbyt długo jednego miejsca',
  ),
  PochodzenieId.bajarz: (
    'Bajarz',
    'wędrowny opowiadacz przedziwnych, zebranych po opłotkach historii — rozpoznawany, choć nie zawsze lubiany',
  ),
  PochodzenieId.dziennikarz: (
    'Dziennikarz',
    'ciekawy świata i napotykanych osób, ma dryg do wyciągania z ludzi informacji',
  ),
  PochodzenieId.pocztylion: (
    'Pocztylion',
    'zaufany doręczyciel cennych przesyłek, obeznany z drogą, zwierzętami i ludźmi',
  ),
  PochodzenieId.etnograf: (
    'Etnograf',
    'podróżnik badający zwyczaje prostego ludu — przekonujący i ciekawy ludzi, z którymi ma dobry kontakt',
  ),
  PochodzenieId.pracownikFabryczny: (
    'Pracownik fabryczny',
    'przyuczony do fachu operator maszyn, przyzwyczajony do długiej pracy, ma krzepę i trochę praktycznej wiedzy',
  ),
  PochodzenieId.komiwojazer: (
    'Komiwojażer',
    'sprzedawca niezwykłych specyfików oraz wiadomości, o ciętym języku i sprawnym rozumie',
  ),
  PochodzenieId.urzednik: (
    'Urzędnik',
    'z konieczności uważny, zwracający uwagę na szczegóły i potrafiący się zachować wobec osób postawionych wyżej w hierarchii',
  ),
  PochodzenieId.guwerner: (
    'Guwerner',
    'wykształcony i obyty, potrafi zainteresować słuchaczy i wymóc posłuch — przynajmniej wśród młodszych',
  ),
  PochodzenieId.lowczy: (
    'Łowczy',
    'opiekun leśnych ostępów i zwierzyny, żyje w harmonii między światem ludzi a krainą zwierząt — wprawny strzelec, zorientowany w terenie, zna sztukę przetrwania',
  ),
  PochodzenieId.kupiecKorzenny: (
    'Kupiec korzenny',
    'dostawca niezwykłych przypraw z dalekich Kolonii — specjalista od negocjacji, księgowości i interesów',
  ),
  PochodzenieId.szarak: (
    'Szarak',
    'pozbawiony majątku szlachcic, o rozpoznawalnym nazwisku i nieskalanym honorze, wprawny w bitce i dawnych historiach',
  ),
  PochodzenieId.zolnierz: (
    'Żołnierz',
    'kręgosłup nowoczesnej armii, zdyscyplinowany, silny i nieugięty',
  ),
  PochodzenieId.duchowny: (
    'Duchowny',
    'wykształcony w teologii i świętych księgach, większość życia spędził na obrzeżach społeczeństwa, ale widok duchownego stroju budzi u innych zaufanie',
  ),
  PochodzenieId.prawnik: (
    'Prawnik',
    'wprawny palestrant, specjalista od retoryki, jurydycznych tajemnic oraz preparowania dokumentów',
  ),
  PochodzenieId.amant: (
    'Amant',
    'uwiódł nie jedną, zyskał od niej trochę majątku i wyruszył omamić kolejne',
  ),
  PochodzenieId.przemyslowiec: (
    'Przemysłowiec',
    'zarządzał brygadą pracowników w fabryce, przyzwyczajony do posłuchu, wprawny organizator',
  ),
  PochodzenieId.plenipotent: (
    'Plenipotent',
    'zarządca dóbr rolnych, rozeznany i obeznany w finansach, nie unikający jednak fizycznej pracy',
  ),
  PochodzenieId.szlachcic: (
    'Szlachcic',
    'dobrze urodzony i wykształcony przedstawiciel odwiecznej elity',
  ),
  PochodzenieId.uczony: (
    'Uczony',
    'specjalista od skomplikowanych dziedzin wiedzy, oczytany teoretyk',
  ),
  PochodzenieId.lekarz: (
    'Lekarz',
    'znawca nowoczesnych sztuk, anatomii, farmacji i biologii',
  ),
  PochodzenieId.dziedzic: (
    'Dziedzic',
    'dobrze sytuowany właściciel majątku — obeznany w dworskich rozrywkach, polityce i retoryce',
  ),
  PochodzenieId.polityk: (
    'Polityk',
    'ambitny człowiek, wchodzący do wielkiej gry, przebiegły, bezwzględny i szanowany',
  ),
  PochodzenieId.oficer: (
    'Oficer',
    'ozdoba rodziny, adept królewskich akademii — sprawny żołnierz i wytrawny taktyk',
  ),
  PochodzenieId.fuksiarz: (
    'Fuksiarz',
    'los jak dotąd zawsze się do niego uśmiechał, zaś z takim szczęściem ciężko nie być ciekawym świata',
  ),
};
