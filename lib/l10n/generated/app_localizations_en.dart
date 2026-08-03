// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Epopeja — Character Sheet';

  @override
  String get charactersEmpty => 'No characters yet. Add the first one.';

  @override
  String get addCharacter => 'Add character';

  @override
  String get characterName => 'Character name';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get deleteCharacterTitle => 'Delete character?';

  @override
  String deleteCharacterBody(Object name) {
    return '$name and its history will be deleted forever.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Close';

  @override
  String get undoTooltip => 'Undo';

  @override
  String get redoTooltip => 'Redo';

  @override
  String get historyTooltip => 'History';

  @override
  String get historyTitle => 'Change history';

  @override
  String get restore => 'Restore';

  @override
  String get printTooltip => 'Print sheet';

  @override
  String get printFailed => 'The print dialog could not be opened.';

  @override
  String get sekcjaWspolczynniki => 'Attributes';

  @override
  String get sekcjaZasoby => 'Resources';

  @override
  String get sekcjaStany => 'States';

  @override
  String get sekcjaEkwipunek => 'Equipment';

  @override
  String get sekcjaUslugi => 'Services';

  @override
  String get sekcjaRomanse => 'Romances';

  @override
  String get sekcjaNotatki => 'Notes';

  @override
  String get imie => 'Name';

  @override
  String get pochodzenie => 'Origin';

  @override
  String get postawa => 'Attitude';

  @override
  String get pozaSlotami => 'Outside the slots';

  @override
  String get poleCialo => 'Body';

  @override
  String get poleRozum => 'Mind';

  @override
  String get poleWola => 'Will';

  @override
  String get poleFama => 'Fame';

  @override
  String get poleOchr => 'PROT';

  @override
  String get poleOchrMax => 'PROT max';

  @override
  String get poleWiarygodnosc => 'Credibility';

  @override
  String get polePP => 'PP';

  @override
  String get skrotWiarygodnosc => 'CR';

  @override
  String get koscPrefiks => 'd';

  @override
  String get testWG => 'Credibility Test';

  @override
  String get wzajemnosc => 'Mutuality';

  @override
  String get stanZmeczenie => 'Fatigue (Body)';

  @override
  String get stanRozkojarzenie => 'Distraction (Mind)';

  @override
  String get stanPoruszenie => 'Agitation (Will)';

  @override
  String get okresWachta => 'watch';

  @override
  String get okresDzien => 'day';

  @override
  String get okresTydzien => 'week';

  @override
  String get okresStala => 'permanent';

  @override
  String get uczucieZainteresowanie => 'Interest (d10)';

  @override
  String get uczucieZauroczenie => 'Infatuation (d8)';

  @override
  String get uczucieZakochanie => 'Love (d6)';

  @override
  String get uczucieObsesja => 'Obsession (d4)';

  @override
  String get obiektObojetny => 'Indifferent';

  @override
  String get obiektZainteresowanie => 'Interest';

  @override
  String get obiektZauroczenie => 'Infatuation';

  @override
  String get obiektZakochanie => 'Love';

  @override
  String get obiektObsesja => 'Obsession';

  @override
  String occupiedPoints(Object x) {
    return 'Occupied points: $x';
  }

  @override
  String get brak => 'none';

  @override
  String get pustySlot => '— empty —';

  @override
  String slotTytul(Object n) {
    return 'Equipment $n';
  }

  @override
  String uslugiPodsumowanie(Object ile, Object zajete, Object skrot) {
    return '$ile · $zajete $skrot occupied';
  }

  @override
  String romansePodsumowanie(Object ile, Object pierwszy) {
    return '$ile · $pierwszy';
  }

  @override
  String uslugaOpis(Object koszt, Object skrot, Object okres) {
    return '$koszt $skrot · $okres';
  }

  @override
  String get addUsluga => 'Add service';

  @override
  String get uslugaNazwa => 'Name';

  @override
  String get uslugaKoszt => 'Cost';

  @override
  String get uslugaOkres => 'Period';

  @override
  String get addRomans => 'Add romance';

  @override
  String get romansObiekt => 'Object of Affection';

  @override
  String get rollFeeling => 'Roll the feeling die';

  @override
  String feelingRoll(Object kosc, Object wynik) {
    return 'Roll $kosc: $wynik';
  }

  @override
  String get efektBrak => 'No effect';

  @override
  String get efektPoglebienie => 'The feeling deepens by one level';

  @override
  String get efektJasnosc => 'Clarity of Mind!';

  @override
  String get efektFrenezja =>
      'Rolled 1 on Obsession — the Frenzy Table (the Bard decides)!';

  @override
  String get jasnoscBody =>
      'Keep the feeling or weaken it by one level (+1 PP). Weakening from Interest ends the romance.';

  @override
  String get jasnoscKeep => 'Keep';

  @override
  String get jasnoscWeaken => 'Weaken (+1 PP)';

  @override
  String testWGResult(Object rzuty, Object straty) {
    return 'Rolls: $rzuty. Credibility lost: $straty.';
  }

  @override
  String get bron => 'Weapon';

  @override
  String get koscObrazen => 'Damage die';

  @override
  String get nieBron => 'Not a weapon';

  @override
  String get bronPalna => 'Firearm';

  @override
  String get rzutObrazen => 'Roll damage';

  @override
  String obrazenia(Object kosc, Object wynik) {
    return 'Damage $kosc: $wynik';
  }

  @override
  String get bronPalnaUwaga =>
      'Firearm: depending on its condition, a result of 1 (well kept) up to 3 (neglected, fouled) deals no damage at all.';

  @override
  String get wybierzZTabeli => 'Pick from the table';

  @override
  String get wlasne => 'Custom…';

  @override
  String get wlasneWpisz => 'Enter your own';

  @override
  String wgOchr(Object wg, Object ochr) {
    return 'CR $wg · PROT $ochr';
  }

  @override
  String startowePP(Object x) {
    return 'starting PP: $x';
  }

  @override
  String kostka(Object x) {
    return 'd12: $x';
  }

  @override
  String get pasujeDoPostaci => 'matches this character';

  @override
  String get histCreated => 'Character created';

  @override
  String histNumber(Object pole, Object stare, Object nowe) {
    return '$pole: $stare → $nowe';
  }

  @override
  String histText(Object pole) {
    return 'Edited: $pole';
  }

  @override
  String histSlot(Object slot, Object nowe) {
    return 'Equipment $slot: $nowe';
  }

  @override
  String histBron(Object slot, Object nazwa, Object kosc) {
    return 'Weapon in slot $slot ($nazwa): $kosc';
  }

  @override
  String histRzutObrazen(Object nazwa, Object kosc, Object wynik) {
    return 'Damage roll ($nazwa): $kosc = $wynik';
  }

  @override
  String histWybor(Object pole, Object wartosc) {
    return '$pole: $wartosc';
  }

  @override
  String histStanOn(Object stan) {
    return 'State applied: $stan';
  }

  @override
  String histStanOff(Object stan) {
    return 'State removed: $stan';
  }

  @override
  String histUslugaAdded(Object nazwa, Object koszt) {
    return 'Service added: $nazwa ($koszt)';
  }

  @override
  String histUslugaRemoved(Object nazwa) {
    return 'Service removed: $nazwa';
  }

  @override
  String histTestWG(Object nazwa, Object rzuty, Object straty) {
    return 'Credibility Test ($nazwa): [$rzuty], losses: $straty';
  }

  @override
  String histRomansAdded(Object obiekt) {
    return 'Romance: $obiekt';
  }

  @override
  String histRomansRemoved(Object obiekt) {
    return 'Romance removed: $obiekt';
  }

  @override
  String histUczucieObiektu(Object obiekt, Object nowe) {
    return 'The Object\'s feeling ($obiekt): $nowe';
  }

  @override
  String histRzutUczucia(
    Object obiekt,
    Object kosc,
    Object wynik,
    Object efekt,
  ) {
    return 'Feeling roll ($obiekt): $kosc = $wynik, $efekt';
  }

  @override
  String histJasnosc(Object obiekt, Object wybor) {
    return 'Clarity of Mind ($obiekt): $wybor';
  }

  @override
  String get wyborZachowanie => 'feeling kept';

  @override
  String get wyborOslabienie => 'feeling weakened (+1 PP)';

  @override
  String get wyborZakonczenie => 'romance ended (+1 PP)';

  @override
  String histRestored(Object czas) {
    return 'Restored the version from $czas';
  }

  @override
  String get histNieznana => 'A change written by a newer version of the app';

  @override
  String get pochNazwaSuchotnik => 'Consumptive';

  @override
  String get pochOpisSuchotnik =>
      'treating the illness swallowed the whole family fortune, and he spent most of his life in bed with books by strange authors — folk tales, history, esoterica and philosophy: he came to know them all';

  @override
  String get pochNazwaUtracjusz => 'Spendthrift';

  @override
  String get pochOpisUtracjusz =>
      'he squandered a small fortune on riotous parties and distant travels — he has seen and learned much, but his pockets are quite empty now';

  @override
  String get pochNazwaPlebejusz => 'Commoner';

  @override
  String get pochOpisPlebejusz =>
      'he counts for little in a world divided by estates, but he knows the worth of hard work and hardships the gentry never tasted';

  @override
  String get pochNazwaWloczega => 'Vagabond';

  @override
  String get pochOpisWloczega =>
      'a restless spirit who can settle nowhere, yet knows how to look after himself and cope in hard conditions';

  @override
  String get pochNazwaInfamis => 'Infamis';

  @override
  String get pochOpisInfamis =>
      'he disgraced his family with an unworthy crime — domineering and persuasive, practised in a fight';

  @override
  String get pochNazwaZeslaniec => 'Exile';

  @override
  String get pochOpisZeslaniec =>
      'he came back from a distant land that left him with nothing but a body hardened by it';

  @override
  String get pochNazwaPoeta => 'Poet';

  @override
  String get pochOpisPoeta =>
      'a young romantic who devoured the poems of acclaimed masters and has now set out to find inspiration for work of his own';

  @override
  String get pochNazwaStudent => 'Student';

  @override
  String get pochOpisStudent =>
      'he is only beginning to study, both the dull sciences and the ones that could change his life — inquisitive and well read';

  @override
  String get pochNazwaBuchalter => 'Bookkeeper';

  @override
  String get pochOpisBuchalter =>
      'a lowly clerk handling the affairs of men richer than himself — an observant mathematician, accountant and analyst';

  @override
  String get pochNazwaOgrodnik => 'Gardener';

  @override
  String get pochOpisOgrodnik =>
      'he knows a thing or two about plants and the blights that plague them — hard work is no stranger to him';

  @override
  String get pochNazwaRobotnik => 'Labourer';

  @override
  String get pochOpisRobotnik =>
      'a typical hired hand who, for all his lack of schooling, has tried more than one trade — tough and resourceful';

  @override
  String get pochNazwaDysydent => 'Dissident';

  @override
  String get pochOpisDysydent =>
      'a sower of unpopular ideas, versed in the art of going unnoticed, never staying long in any one place';

  @override
  String get pochNazwaBajarz => 'Storyteller';

  @override
  String get pochOpisBajarz =>
      'a wandering teller of strange tales gathered along the back lanes — recognised, though not always liked';

  @override
  String get pochNazwaDziennikarz => 'Journalist';

  @override
  String get pochOpisDziennikarz =>
      'curious about the world and the people he meets, with a knack for drawing information out of them';

  @override
  String get pochNazwaPocztylion => 'Postilion';

  @override
  String get pochOpisPocztylion =>
      'a trusted carrier of valuable parcels, at home with the road, with animals and with people';

  @override
  String get pochNazwaEtnograf => 'Ethnographer';

  @override
  String get pochOpisEtnograf =>
      'a traveller studying the customs of the common folk — persuasive, curious about people and good at reaching them';

  @override
  String get pochNazwaPracownikFabryczny => 'Factory worker';

  @override
  String get pochOpisPracownikFabryczny =>
      'a machine operator trained on the job and used to long shifts, with muscle and a little practical knowledge';

  @override
  String get pochNazwaKomiwojazer => 'Travelling salesman';

  @override
  String get pochOpisKomiwojazer =>
      'a pedlar of curious remedies and of news, with a sharp tongue and a quick mind';

  @override
  String get pochNazwaUrzednik => 'Official';

  @override
  String get pochOpisUrzednik =>
      'attentive out of necessity, mindful of detail and able to conduct himself before those set above him';

  @override
  String get pochNazwaGuwerner => 'Tutor';

  @override
  String get pochOpisGuwerner =>
      'educated and worldly, able to hold an audience and command obedience — at least among the young';

  @override
  String get pochNazwaLowczy => 'Huntsman';

  @override
  String get pochOpisLowczy =>
      'keeper of the forest depths and its game, living in harmony between the world of men and the realm of beasts — a fine shot, sure of the terrain, versed in survival';

  @override
  String get pochNazwaKupiecKorzenny => 'Spice merchant';

  @override
  String get pochOpisKupiecKorzenny =>
      'a supplier of extraordinary spices from the distant Colonies — a specialist in negotiation, bookkeeping and business';

  @override
  String get pochNazwaSzarak => 'Landless noble';

  @override
  String get pochOpisSzarak =>
      'a nobleman stripped of his estate, with a name people know and honour unblemished, handy in a brawl and in old histories';

  @override
  String get pochNazwaZolnierz => 'Soldier';

  @override
  String get pochOpisZolnierz =>
      'the backbone of a modern army: disciplined, strong and unyielding';

  @override
  String get pochNazwaDuchowny => 'Clergyman';

  @override
  String get pochOpisDuchowny =>
      'schooled in theology and the holy books, he has spent most of his life at the edges of society, yet the sight of clerical dress earns other people\'s trust';

  @override
  String get pochNazwaPrawnik => 'Lawyer';

  @override
  String get pochOpisPrawnik =>
      'a practised advocate, expert in rhetoric, in the mysteries of the law and in the doctoring of documents';

  @override
  String get pochNazwaAmant => 'Amant';

  @override
  String get pochOpisAmant =>
      'he seduced more than one woman, gained some fortune by it, and set out to beguile the next';

  @override
  String get pochNazwaPrzemyslowiec => 'Industrialist';

  @override
  String get pochOpisPrzemyslowiec =>
      'he ran a gang of workers at a factory, is used to being obeyed and is a capable organiser';

  @override
  String get pochNazwaPlenipotent => 'Plenipotent';

  @override
  String get pochOpisPlenipotent =>
      'a steward of farming estates, shrewd and versed in finance, yet not one to avoid physical work';

  @override
  String get pochNazwaSzlachcic => 'Nobleman';

  @override
  String get pochOpisSzlachcic =>
      'a well-born and well-educated member of the age-old elite';

  @override
  String get pochNazwaUczony => 'Scholar';

  @override
  String get pochOpisUczony =>
      'a specialist in the intricate fields of knowledge, a well-read theorist';

  @override
  String get pochNazwaLekarz => 'Physician';

  @override
  String get pochOpisLekarz =>
      'a master of the modern arts: anatomy, pharmacy and biology';

  @override
  String get pochNazwaDziedzic => 'Squire';

  @override
  String get pochOpisDziedzic =>
      'a well-off landowner — at ease with courtly pastimes, with politics and with rhetoric';

  @override
  String get pochNazwaPolityk => 'Politician';

  @override
  String get pochOpisPolityk =>
      'an ambitious man entering the great game: cunning, ruthless and respected';

  @override
  String get pochNazwaOficer => 'Officer';

  @override
  String get pochOpisOficer =>
      'the ornament of his family and a graduate of the royal academies — a capable soldier and a seasoned tactician';

  @override
  String get pochNazwaFuksiarz => 'Lucky devil';

  @override
  String get pochOpisFuksiarz =>
      'fortune has smiled on him every time so far, and with luck like that it is hard not to be curious about the world';

  @override
  String get postawaNazwaNieszczesliwieZakochany => 'Unhappily in love';

  @override
  String get postawaPytanieNieszczesliwieZakochany =>
      'how much is he ready to sacrifice for love?';

  @override
  String get postawaNazwaSpragnionyCzynu => 'Hungry for deeds';

  @override
  String get postawaPytanieSpragnionyCzynu =>
      'what does he seek in great deeds?';

  @override
  String get postawaNazwaUfnyOpatrznosci => 'Trusting in Providence';

  @override
  String get postawaPytanieUfnyOpatrznosci =>
      'how far will he carry his trust?';

  @override
  String get postawaNazwaZdystansowanyTworca => 'Detached creator';

  @override
  String get postawaPytanieZdystansowanyTworca =>
      'why does he flee from his own work?';

  @override
  String get postawaNazwaOdkrywcaNieznanego => 'Explorer of the unknown';

  @override
  String get postawaPytanieOdkrywcaNieznanego =>
      'why does the world interest him?';

  @override
  String get postawaNazwaZbiegZPrzeszlosci => 'Fugitive from the past';

  @override
  String get postawaPytanieZbiegZPrzeszlosci => 'what forced him to flee?';

  @override
  String get postawaNazwaOdkrywcaTradycji => 'Discoverer of tradition';

  @override
  String get postawaPytanieOdkrywcaTradycji =>
      'why does he value a bond with history?';

  @override
  String get postawaNazwaEzoteryk => 'Esotericist';

  @override
  String get postawaPytanieEzoteryk =>
      'what secrets does he seek in the other world?';

  @override
  String get postawaNazwaBadaczNatury => 'Student of nature';

  @override
  String get postawaPytanieBadaczNatury =>
      'what disquiet does he hide out among the wilds?';

  @override
  String get postawaNazwaDandys => 'Dandy';

  @override
  String get postawaPytanieDandys =>
      'what does he hide behind a beautiful surface?';

  @override
  String get postawaNazwaMedium => 'Medium';

  @override
  String get postawaPytanieMedium => 'why do the spirits reach out to him?';

  @override
  String get postawaNazwaZatrwozonyObserwator => 'Fearful observer';

  @override
  String get postawaPytanieZatrwozonyObserwator =>
      'what in the world terrifies him?';
}
