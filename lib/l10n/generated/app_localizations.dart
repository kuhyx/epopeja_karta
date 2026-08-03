import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pl, this message translates to:
  /// **'Epopeja — Karta Postaci'**
  String get appTitle;

  /// No description provided for @charactersEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak postaci. Dodaj pierwszą.'**
  String get charactersEmpty;

  /// No description provided for @addCharacter.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj postać'**
  String get addCharacter;

  /// No description provided for @characterName.
  ///
  /// In pl, this message translates to:
  /// **'Imię postaci'**
  String get characterName;

  /// No description provided for @unnamed.
  ///
  /// In pl, this message translates to:
  /// **'Bez imienia'**
  String get unnamed;

  /// No description provided for @deleteCharacterTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć postać?'**
  String get deleteCharacterTitle;

  /// No description provided for @deleteCharacterBody.
  ///
  /// In pl, this message translates to:
  /// **'{name} zostanie trwale usunięta wraz z historią.'**
  String deleteCharacterBody(Object name);

  /// No description provided for @cancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get delete;

  /// No description provided for @ok.
  ///
  /// In pl, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @close.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij'**
  String get close;

  /// No description provided for @undoTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Cofnij'**
  String get undoTooltip;

  /// No description provided for @redoTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Ponów'**
  String get redoTooltip;

  /// No description provided for @historyTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Historia'**
  String get historyTooltip;

  /// No description provided for @historyTitle.
  ///
  /// In pl, this message translates to:
  /// **'Historia zmian'**
  String get historyTitle;

  /// No description provided for @restore.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć'**
  String get restore;

  /// No description provided for @printTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Drukuj kartę'**
  String get printTooltip;

  /// No description provided for @printFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć wydruku.'**
  String get printFailed;

  /// No description provided for @sekcjaWspolczynniki.
  ///
  /// In pl, this message translates to:
  /// **'Współczynniki'**
  String get sekcjaWspolczynniki;

  /// No description provided for @sekcjaZasoby.
  ///
  /// In pl, this message translates to:
  /// **'Zasoby'**
  String get sekcjaZasoby;

  /// No description provided for @sekcjaStany.
  ///
  /// In pl, this message translates to:
  /// **'Stany'**
  String get sekcjaStany;

  /// No description provided for @sekcjaEkwipunek.
  ///
  /// In pl, this message translates to:
  /// **'Ekwipunek'**
  String get sekcjaEkwipunek;

  /// No description provided for @sekcjaUslugi.
  ///
  /// In pl, this message translates to:
  /// **'Usługi'**
  String get sekcjaUslugi;

  /// No description provided for @sekcjaRomanse.
  ///
  /// In pl, this message translates to:
  /// **'Romanse'**
  String get sekcjaRomanse;

  /// No description provided for @sekcjaNotatki.
  ///
  /// In pl, this message translates to:
  /// **'Notatki'**
  String get sekcjaNotatki;

  /// No description provided for @imie.
  ///
  /// In pl, this message translates to:
  /// **'Imię'**
  String get imie;

  /// No description provided for @pochodzenie.
  ///
  /// In pl, this message translates to:
  /// **'Pochodzenie'**
  String get pochodzenie;

  /// No description provided for @postawa.
  ///
  /// In pl, this message translates to:
  /// **'Postawa'**
  String get postawa;

  /// No description provided for @pozaSlotami.
  ///
  /// In pl, this message translates to:
  /// **'Poza slotami'**
  String get pozaSlotami;

  /// No description provided for @poleCialo.
  ///
  /// In pl, this message translates to:
  /// **'Ciało'**
  String get poleCialo;

  /// No description provided for @poleRozum.
  ///
  /// In pl, this message translates to:
  /// **'Rozum'**
  String get poleRozum;

  /// No description provided for @poleWola.
  ///
  /// In pl, this message translates to:
  /// **'Wola'**
  String get poleWola;

  /// No description provided for @poleFama.
  ///
  /// In pl, this message translates to:
  /// **'Fama'**
  String get poleFama;

  /// No description provided for @poleOchr.
  ///
  /// In pl, this message translates to:
  /// **'OCHR'**
  String get poleOchr;

  /// No description provided for @poleOchrMax.
  ///
  /// In pl, this message translates to:
  /// **'OCHR maks.'**
  String get poleOchrMax;

  /// No description provided for @poleWiarygodnosc.
  ///
  /// In pl, this message translates to:
  /// **'Wiarygodność'**
  String get poleWiarygodnosc;

  /// No description provided for @polePP.
  ///
  /// In pl, this message translates to:
  /// **'PP'**
  String get polePP;

  /// No description provided for @skrotWiarygodnosc.
  ///
  /// In pl, this message translates to:
  /// **'WG'**
  String get skrotWiarygodnosc;

  /// No description provided for @koscPrefiks.
  ///
  /// In pl, this message translates to:
  /// **'k'**
  String get koscPrefiks;

  /// No description provided for @testWG.
  ///
  /// In pl, this message translates to:
  /// **'Test Wiarygodności'**
  String get testWG;

  /// No description provided for @wzajemnosc.
  ///
  /// In pl, this message translates to:
  /// **'Wzajemność'**
  String get wzajemnosc;

  /// No description provided for @stanZmeczenie.
  ///
  /// In pl, this message translates to:
  /// **'Zmęczenie (Ciało)'**
  String get stanZmeczenie;

  /// No description provided for @stanRozkojarzenie.
  ///
  /// In pl, this message translates to:
  /// **'Rozkojarzenie (Rozum)'**
  String get stanRozkojarzenie;

  /// No description provided for @stanPoruszenie.
  ///
  /// In pl, this message translates to:
  /// **'Poruszenie (Wola)'**
  String get stanPoruszenie;

  /// No description provided for @okresWachta.
  ///
  /// In pl, this message translates to:
  /// **'wachta'**
  String get okresWachta;

  /// No description provided for @okresDzien.
  ///
  /// In pl, this message translates to:
  /// **'dzień'**
  String get okresDzien;

  /// No description provided for @okresTydzien.
  ///
  /// In pl, this message translates to:
  /// **'tydzień'**
  String get okresTydzien;

  /// No description provided for @okresStala.
  ///
  /// In pl, this message translates to:
  /// **'stała'**
  String get okresStala;

  /// No description provided for @uczucieZainteresowanie.
  ///
  /// In pl, this message translates to:
  /// **'Zainteresowanie (k10)'**
  String get uczucieZainteresowanie;

  /// No description provided for @uczucieZauroczenie.
  ///
  /// In pl, this message translates to:
  /// **'Zauroczenie (k8)'**
  String get uczucieZauroczenie;

  /// No description provided for @uczucieZakochanie.
  ///
  /// In pl, this message translates to:
  /// **'Zakochanie (k6)'**
  String get uczucieZakochanie;

  /// No description provided for @uczucieObsesja.
  ///
  /// In pl, this message translates to:
  /// **'Obsesja (k4)'**
  String get uczucieObsesja;

  /// No description provided for @obiektObojetny.
  ///
  /// In pl, this message translates to:
  /// **'Obojętny'**
  String get obiektObojetny;

  /// No description provided for @obiektZainteresowanie.
  ///
  /// In pl, this message translates to:
  /// **'Zainteresowanie'**
  String get obiektZainteresowanie;

  /// No description provided for @obiektZauroczenie.
  ///
  /// In pl, this message translates to:
  /// **'Zauroczenie'**
  String get obiektZauroczenie;

  /// No description provided for @obiektZakochanie.
  ///
  /// In pl, this message translates to:
  /// **'Zakochanie'**
  String get obiektZakochanie;

  /// No description provided for @obiektObsesja.
  ///
  /// In pl, this message translates to:
  /// **'Obsesja'**
  String get obiektObsesja;

  /// No description provided for @occupiedPoints.
  ///
  /// In pl, this message translates to:
  /// **'Zajęte punkty: {x}'**
  String occupiedPoints(Object x);

  /// No description provided for @brak.
  ///
  /// In pl, this message translates to:
  /// **'brak'**
  String get brak;

  /// No description provided for @pustySlot.
  ///
  /// In pl, this message translates to:
  /// **'— puste —'**
  String get pustySlot;

  /// No description provided for @slotTytul.
  ///
  /// In pl, this message translates to:
  /// **'Ekwipunek {n}'**
  String slotTytul(Object n);

  /// No description provided for @uslugiPodsumowanie.
  ///
  /// In pl, this message translates to:
  /// **'{ile} · zajęte {zajete} {skrot}'**
  String uslugiPodsumowanie(Object ile, Object zajete, Object skrot);

  /// No description provided for @romansePodsumowanie.
  ///
  /// In pl, this message translates to:
  /// **'{ile} · {pierwszy}'**
  String romansePodsumowanie(Object ile, Object pierwszy);

  /// No description provided for @uslugaOpis.
  ///
  /// In pl, this message translates to:
  /// **'{koszt} {skrot} · {okres}'**
  String uslugaOpis(Object koszt, Object skrot, Object okres);

  /// No description provided for @addUsluga.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj usługę'**
  String get addUsluga;

  /// No description provided for @uslugaNazwa.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa'**
  String get uslugaNazwa;

  /// No description provided for @uslugaKoszt.
  ///
  /// In pl, this message translates to:
  /// **'Koszt'**
  String get uslugaKoszt;

  /// No description provided for @uslugaOkres.
  ///
  /// In pl, this message translates to:
  /// **'Okres'**
  String get uslugaOkres;

  /// No description provided for @addRomans.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj romans'**
  String get addRomans;

  /// No description provided for @romansObiekt.
  ///
  /// In pl, this message translates to:
  /// **'Obiekt Uczuć'**
  String get romansObiekt;

  /// No description provided for @rollFeeling.
  ///
  /// In pl, this message translates to:
  /// **'Rzut kością uczucia'**
  String get rollFeeling;

  /// No description provided for @feelingRoll.
  ///
  /// In pl, this message translates to:
  /// **'Rzut {kosc}: {wynik}'**
  String feelingRoll(Object kosc, Object wynik);

  /// No description provided for @efektBrak.
  ///
  /// In pl, this message translates to:
  /// **'Bez efektu'**
  String get efektBrak;

  /// No description provided for @efektPoglebienie.
  ///
  /// In pl, this message translates to:
  /// **'Uczucie pogłębia się o jeden stopień'**
  String get efektPoglebienie;

  /// No description provided for @efektJasnosc.
  ///
  /// In pl, this message translates to:
  /// **'Jasność Umysłu!'**
  String get efektJasnosc;

  /// No description provided for @efektFrenezja.
  ///
  /// In pl, this message translates to:
  /// **'Wynik 1 przy Obsesji — Tabela Frenezji (Wieszcz)!'**
  String get efektFrenezja;

  /// No description provided for @jasnoscBody.
  ///
  /// In pl, this message translates to:
  /// **'Zachowaj uczucie albo osłab je o jeden poziom (+1 PP). Osłabienie z poziomu Zainteresowania kończy romans.'**
  String get jasnoscBody;

  /// No description provided for @jasnoscKeep.
  ///
  /// In pl, this message translates to:
  /// **'Zachowaj'**
  String get jasnoscKeep;

  /// No description provided for @jasnoscWeaken.
  ///
  /// In pl, this message translates to:
  /// **'Osłab (+1 PP)'**
  String get jasnoscWeaken;

  /// No description provided for @testWGResult.
  ///
  /// In pl, this message translates to:
  /// **'Rzuty: {rzuty}. Utracona Wiarygodność: {straty}.'**
  String testWGResult(Object rzuty, Object straty);

  /// No description provided for @bron.
  ///
  /// In pl, this message translates to:
  /// **'Broń'**
  String get bron;

  /// No description provided for @koscObrazen.
  ///
  /// In pl, this message translates to:
  /// **'Kość obrażeń'**
  String get koscObrazen;

  /// No description provided for @nieBron.
  ///
  /// In pl, this message translates to:
  /// **'Nie broń'**
  String get nieBron;

  /// No description provided for @bronPalna.
  ///
  /// In pl, this message translates to:
  /// **'Broń palna'**
  String get bronPalna;

  /// No description provided for @rzutObrazen.
  ///
  /// In pl, this message translates to:
  /// **'Rzut na obrażenia'**
  String get rzutObrazen;

  /// No description provided for @obrazenia.
  ///
  /// In pl, this message translates to:
  /// **'Obrażenia {kosc}: {wynik}'**
  String obrazenia(Object kosc, Object wynik);

  /// No description provided for @bronPalnaUwaga.
  ///
  /// In pl, this message translates to:
  /// **'Broń palna: zależnie od stanu wynik 1 (dobrze utrzymana) do 3 (zaniedbana, brudna) nie zadaje obrażeń w ogóle.'**
  String get bronPalnaUwaga;

  /// No description provided for @wybierzZTabeli.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz z tabeli'**
  String get wybierzZTabeli;

  /// No description provided for @wlasne.
  ///
  /// In pl, this message translates to:
  /// **'Własne…'**
  String get wlasne;

  /// No description provided for @wlasneWpisz.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz własne'**
  String get wlasneWpisz;

  /// No description provided for @wgOchr.
  ///
  /// In pl, this message translates to:
  /// **'WG {wg} · OCHR {ochr}'**
  String wgOchr(Object wg, Object ochr);

  /// No description provided for @startowePP.
  ///
  /// In pl, this message translates to:
  /// **'startowe PP: {x}'**
  String startowePP(Object x);

  /// No description provided for @kostka.
  ///
  /// In pl, this message translates to:
  /// **'k12: {x}'**
  String kostka(Object x);

  /// No description provided for @pasujeDoPostaci.
  ///
  /// In pl, this message translates to:
  /// **'pasuje do tej postaci'**
  String get pasujeDoPostaci;

  /// No description provided for @histCreated.
  ///
  /// In pl, this message translates to:
  /// **'Utworzono postać'**
  String get histCreated;

  /// No description provided for @histNumber.
  ///
  /// In pl, this message translates to:
  /// **'{pole}: {stare} → {nowe}'**
  String histNumber(Object pole, Object stare, Object nowe);

  /// No description provided for @histText.
  ///
  /// In pl, this message translates to:
  /// **'Zmieniono: {pole}'**
  String histText(Object pole);

  /// No description provided for @histSlot.
  ///
  /// In pl, this message translates to:
  /// **'Ekwipunek {slot}: {nowe}'**
  String histSlot(Object slot, Object nowe);

  /// No description provided for @histBron.
  ///
  /// In pl, this message translates to:
  /// **'Broń w slocie {slot} ({nazwa}): {kosc}'**
  String histBron(Object slot, Object nazwa, Object kosc);

  /// No description provided for @histRzutObrazen.
  ///
  /// In pl, this message translates to:
  /// **'Rzut na obrażenia ({nazwa}): {kosc} = {wynik}'**
  String histRzutObrazen(Object nazwa, Object kosc, Object wynik);

  /// No description provided for @histWybor.
  ///
  /// In pl, this message translates to:
  /// **'{pole}: {wartosc}'**
  String histWybor(Object pole, Object wartosc);

  /// No description provided for @histStanOn.
  ///
  /// In pl, this message translates to:
  /// **'Stan nałożony: {stan}'**
  String histStanOn(Object stan);

  /// No description provided for @histStanOff.
  ///
  /// In pl, this message translates to:
  /// **'Stan zdjęty: {stan}'**
  String histStanOff(Object stan);

  /// No description provided for @histUslugaAdded.
  ///
  /// In pl, this message translates to:
  /// **'Usługa dodana: {nazwa} ({koszt})'**
  String histUslugaAdded(Object nazwa, Object koszt);

  /// No description provided for @histUslugaRemoved.
  ///
  /// In pl, this message translates to:
  /// **'Usługa usunięta: {nazwa}'**
  String histUslugaRemoved(Object nazwa);

  /// No description provided for @histTestWG.
  ///
  /// In pl, this message translates to:
  /// **'Test Wiarygodności ({nazwa}): [{rzuty}], straty: {straty}'**
  String histTestWG(Object nazwa, Object rzuty, Object straty);

  /// No description provided for @histRomansAdded.
  ///
  /// In pl, this message translates to:
  /// **'Romans: {obiekt}'**
  String histRomansAdded(Object obiekt);

  /// No description provided for @histRomansRemoved.
  ///
  /// In pl, this message translates to:
  /// **'Romans usunięty: {obiekt}'**
  String histRomansRemoved(Object obiekt);

  /// No description provided for @histUczucieObiektu.
  ///
  /// In pl, this message translates to:
  /// **'Uczucie Obiektu ({obiekt}): {nowe}'**
  String histUczucieObiektu(Object obiekt, Object nowe);

  /// No description provided for @histRzutUczucia.
  ///
  /// In pl, this message translates to:
  /// **'Rzut uczucia ({obiekt}): {kosc} = {wynik}, {efekt}'**
  String histRzutUczucia(
    Object obiekt,
    Object kosc,
    Object wynik,
    Object efekt,
  );

  /// No description provided for @histJasnosc.
  ///
  /// In pl, this message translates to:
  /// **'Jasność Umysłu ({obiekt}): {wybor}'**
  String histJasnosc(Object obiekt, Object wybor);

  /// No description provided for @wyborZachowanie.
  ///
  /// In pl, this message translates to:
  /// **'uczucie zachowane'**
  String get wyborZachowanie;

  /// No description provided for @wyborOslabienie.
  ///
  /// In pl, this message translates to:
  /// **'uczucie osłabione (+1 PP)'**
  String get wyborOslabienie;

  /// No description provided for @wyborZakonczenie.
  ///
  /// In pl, this message translates to:
  /// **'romans zakończony (+1 PP)'**
  String get wyborZakonczenie;

  /// No description provided for @histRestored.
  ///
  /// In pl, this message translates to:
  /// **'Przywrócono wersję z {czas}'**
  String histRestored(Object czas);

  /// No description provided for @histNieznana.
  ///
  /// In pl, this message translates to:
  /// **'Zmiana zapisana przez nowszą wersję aplikacji'**
  String get histNieznana;

  /// No description provided for @pochNazwaSuchotnik.
  ///
  /// In pl, this message translates to:
  /// **'Suchotnik'**
  String get pochNazwaSuchotnik;

  /// No description provided for @pochOpisSuchotnik.
  ///
  /// In pl, this message translates to:
  /// **'leczenie choroby pochłonęło cały majątek rodziny, a większość życia spędził w łóżku z książkami dziwnych autorów — ludowe klechdy, historia, ezoteryka i filozofia — poznał je wszystkie'**
  String get pochOpisSuchotnik;

  /// No description provided for @pochNazwaUtracjusz.
  ///
  /// In pl, this message translates to:
  /// **'Utracjusz'**
  String get pochNazwaUtracjusz;

  /// No description provided for @pochOpisUtracjusz.
  ///
  /// In pl, this message translates to:
  /// **'przepuścił małą fortunę w trakcie hucznych zabaw i dalekich podróży — wiele widział i poznał, ale kieszenie ma już zupełnie puste'**
  String get pochOpisUtracjusz;

  /// No description provided for @pochNazwaPlebejusz.
  ///
  /// In pl, this message translates to:
  /// **'Plebejusz'**
  String get pochNazwaPlebejusz;

  /// No description provided for @pochOpisPlebejusz.
  ///
  /// In pl, this message translates to:
  /// **'niewiele znaczy w świecie stanowych podziałów, ale zna wartość ciężkiej pracy i trudy, których panowie nie kosztowali'**
  String get pochOpisPlebejusz;

  /// No description provided for @pochNazwaWloczega.
  ///
  /// In pl, this message translates to:
  /// **'Włóczęga'**
  String get pochNazwaWloczega;

  /// No description provided for @pochOpisWloczega.
  ///
  /// In pl, this message translates to:
  /// **'niespokojny duch, który nigdzie nie potrafi zagrzać miejsca, jednak umie zadbać o siebie i poradzić sobie w trudnych warunkach'**
  String get pochOpisWloczega;

  /// No description provided for @pochNazwaInfamis.
  ///
  /// In pl, this message translates to:
  /// **'Infamis'**
  String get pochNazwaInfamis;

  /// No description provided for @pochOpisInfamis.
  ///
  /// In pl, this message translates to:
  /// **'zhańbił rodzinę niegodnym przestępstwem — dominujący i przekonujący, wprawny w walce'**
  String get pochOpisInfamis;

  /// No description provided for @pochNazwaZeslaniec.
  ///
  /// In pl, this message translates to:
  /// **'Zesłaniec'**
  String get pochNazwaZeslaniec;

  /// No description provided for @pochOpisZeslaniec.
  ///
  /// In pl, this message translates to:
  /// **'powrócił z dalekiego kraju, który zostawił go z niczym, lecz zahartował jego ciało'**
  String get pochOpisZeslaniec;

  /// No description provided for @pochNazwaPoeta.
  ///
  /// In pl, this message translates to:
  /// **'Poeta'**
  String get pochNazwaPoeta;

  /// No description provided for @pochOpisPoeta.
  ///
  /// In pl, this message translates to:
  /// **'młody romantyk, zaczytywał się poematami uznanych twórców, teraz wyruszył szukać inspiracji do własnej twórczości'**
  String get pochOpisPoeta;

  /// No description provided for @pochNazwaStudent.
  ///
  /// In pl, this message translates to:
  /// **'Student'**
  String get pochNazwaStudent;

  /// No description provided for @pochOpisStudent.
  ///
  /// In pl, this message translates to:
  /// **'dopiero zaczyna zgłębiać nauki, zarówno te nudne jak i te, które mogą zmienić jego życie — ciekawski i oczytany'**
  String get pochOpisStudent;

  /// No description provided for @pochNazwaBuchalter.
  ///
  /// In pl, this message translates to:
  /// **'Buchalter'**
  String get pochNazwaBuchalter;

  /// No description provided for @pochOpisBuchalter.
  ///
  /// In pl, this message translates to:
  /// **'nisko postawiony pracownik zajmujący się sprawami bogatszych od niego — spostrzegawczy matematyk, księgowy i analityk'**
  String get pochOpisBuchalter;

  /// No description provided for @pochNazwaOgrodnik.
  ///
  /// In pl, this message translates to:
  /// **'Ogrodnik'**
  String get pochNazwaOgrodnik;

  /// No description provided for @pochOpisOgrodnik.
  ///
  /// In pl, this message translates to:
  /// **'wie niejedno o roślinach oraz zarazach, które je męczą — ciężka praca mu nie obca'**
  String get pochOpisOgrodnik;

  /// No description provided for @pochNazwaRobotnik.
  ///
  /// In pl, this message translates to:
  /// **'Robotnik'**
  String get pochNazwaRobotnik;

  /// No description provided for @pochOpisRobotnik.
  ///
  /// In pl, this message translates to:
  /// **'typowy pracownik najemny, mimo braku wykształcenia próbował już niejednego fachu — wytrzymały i zaradny'**
  String get pochOpisRobotnik;

  /// No description provided for @pochNazwaDysydent.
  ///
  /// In pl, this message translates to:
  /// **'Dysydent'**
  String get pochNazwaDysydent;

  /// No description provided for @pochOpisDysydent.
  ///
  /// In pl, this message translates to:
  /// **'rozsadnik niepopularnych idei, obeznany w sztuce pozostawania niedostrzeżonym, nigdy nie zagrzał zbyt długo jednego miejsca'**
  String get pochOpisDysydent;

  /// No description provided for @pochNazwaBajarz.
  ///
  /// In pl, this message translates to:
  /// **'Bajarz'**
  String get pochNazwaBajarz;

  /// No description provided for @pochOpisBajarz.
  ///
  /// In pl, this message translates to:
  /// **'wędrowny opowiadacz przedziwnych, zebranych po opłotkach historii — rozpoznawany, choć nie zawsze lubiany'**
  String get pochOpisBajarz;

  /// No description provided for @pochNazwaDziennikarz.
  ///
  /// In pl, this message translates to:
  /// **'Dziennikarz'**
  String get pochNazwaDziennikarz;

  /// No description provided for @pochOpisDziennikarz.
  ///
  /// In pl, this message translates to:
  /// **'ciekawy świata i napotykanych osób, ma dryg do wyciągania z ludzi informacji'**
  String get pochOpisDziennikarz;

  /// No description provided for @pochNazwaPocztylion.
  ///
  /// In pl, this message translates to:
  /// **'Pocztylion'**
  String get pochNazwaPocztylion;

  /// No description provided for @pochOpisPocztylion.
  ///
  /// In pl, this message translates to:
  /// **'zaufany doręczyciel cennych przesyłek, obeznany z drogą, zwierzętami i ludźmi'**
  String get pochOpisPocztylion;

  /// No description provided for @pochNazwaEtnograf.
  ///
  /// In pl, this message translates to:
  /// **'Etnograf'**
  String get pochNazwaEtnograf;

  /// No description provided for @pochOpisEtnograf.
  ///
  /// In pl, this message translates to:
  /// **'podróżnik badający zwyczaje prostego ludu — przekonujący i ciekawy ludzi, z którymi ma dobry kontakt'**
  String get pochOpisEtnograf;

  /// No description provided for @pochNazwaPracownikFabryczny.
  ///
  /// In pl, this message translates to:
  /// **'Pracownik fabryczny'**
  String get pochNazwaPracownikFabryczny;

  /// No description provided for @pochOpisPracownikFabryczny.
  ///
  /// In pl, this message translates to:
  /// **'przyuczony do fachu operator maszyn, przyzwyczajony do długiej pracy, ma krzepę i trochę praktycznej wiedzy'**
  String get pochOpisPracownikFabryczny;

  /// No description provided for @pochNazwaKomiwojazer.
  ///
  /// In pl, this message translates to:
  /// **'Komiwojażer'**
  String get pochNazwaKomiwojazer;

  /// No description provided for @pochOpisKomiwojazer.
  ///
  /// In pl, this message translates to:
  /// **'sprzedawca niezwykłych specyfików oraz wiadomości, o ciętym języku i sprawnym rozumie'**
  String get pochOpisKomiwojazer;

  /// No description provided for @pochNazwaUrzednik.
  ///
  /// In pl, this message translates to:
  /// **'Urzędnik'**
  String get pochNazwaUrzednik;

  /// No description provided for @pochOpisUrzednik.
  ///
  /// In pl, this message translates to:
  /// **'z konieczności uważny, zwracający uwagę na szczegóły i potrafiący się zachować wobec osób postawionych wyżej w hierarchii'**
  String get pochOpisUrzednik;

  /// No description provided for @pochNazwaGuwerner.
  ///
  /// In pl, this message translates to:
  /// **'Guwerner'**
  String get pochNazwaGuwerner;

  /// No description provided for @pochOpisGuwerner.
  ///
  /// In pl, this message translates to:
  /// **'wykształcony i obyty, potrafi zainteresować słuchaczy i wymóc posłuch — przynajmniej wśród młodszych'**
  String get pochOpisGuwerner;

  /// No description provided for @pochNazwaLowczy.
  ///
  /// In pl, this message translates to:
  /// **'Łowczy'**
  String get pochNazwaLowczy;

  /// No description provided for @pochOpisLowczy.
  ///
  /// In pl, this message translates to:
  /// **'opiekun leśnych ostępów i zwierzyny, żyje w harmonii między światem ludzi a krainą zwierząt — wprawny strzelec, zorientowany w terenie, zna sztukę przetrwania'**
  String get pochOpisLowczy;

  /// No description provided for @pochNazwaKupiecKorzenny.
  ///
  /// In pl, this message translates to:
  /// **'Kupiec korzenny'**
  String get pochNazwaKupiecKorzenny;

  /// No description provided for @pochOpisKupiecKorzenny.
  ///
  /// In pl, this message translates to:
  /// **'dostawca niezwykłych przypraw z dalekich Kolonii — specjalista od negocjacji, księgowości i interesów'**
  String get pochOpisKupiecKorzenny;

  /// No description provided for @pochNazwaSzarak.
  ///
  /// In pl, this message translates to:
  /// **'Szarak'**
  String get pochNazwaSzarak;

  /// No description provided for @pochOpisSzarak.
  ///
  /// In pl, this message translates to:
  /// **'pozbawiony majątku szlachcic, o rozpoznawalnym nazwisku i nieskalanym honorze, wprawny w bitce i dawnych historiach'**
  String get pochOpisSzarak;

  /// No description provided for @pochNazwaZolnierz.
  ///
  /// In pl, this message translates to:
  /// **'Żołnierz'**
  String get pochNazwaZolnierz;

  /// No description provided for @pochOpisZolnierz.
  ///
  /// In pl, this message translates to:
  /// **'kręgosłup nowoczesnej armii, zdyscyplinowany, silny i nieugięty'**
  String get pochOpisZolnierz;

  /// No description provided for @pochNazwaDuchowny.
  ///
  /// In pl, this message translates to:
  /// **'Duchowny'**
  String get pochNazwaDuchowny;

  /// No description provided for @pochOpisDuchowny.
  ///
  /// In pl, this message translates to:
  /// **'wykształcony w teologii i świętych księgach, większość życia spędził na obrzeżach społeczeństwa, ale widok duchownego stroju budzi u innych zaufanie'**
  String get pochOpisDuchowny;

  /// No description provided for @pochNazwaPrawnik.
  ///
  /// In pl, this message translates to:
  /// **'Prawnik'**
  String get pochNazwaPrawnik;

  /// No description provided for @pochOpisPrawnik.
  ///
  /// In pl, this message translates to:
  /// **'wprawny palestrant, specjalista od retoryki, jurydycznych tajemnic oraz preparowania dokumentów'**
  String get pochOpisPrawnik;

  /// No description provided for @pochNazwaAmant.
  ///
  /// In pl, this message translates to:
  /// **'Amant'**
  String get pochNazwaAmant;

  /// No description provided for @pochOpisAmant.
  ///
  /// In pl, this message translates to:
  /// **'uwiódł nie jedną, zyskał od niej trochę majątku i wyruszył omamić kolejne'**
  String get pochOpisAmant;

  /// No description provided for @pochNazwaPrzemyslowiec.
  ///
  /// In pl, this message translates to:
  /// **'Przemysłowiec'**
  String get pochNazwaPrzemyslowiec;

  /// No description provided for @pochOpisPrzemyslowiec.
  ///
  /// In pl, this message translates to:
  /// **'zarządzał brygadą pracowników w fabryce, przyzwyczajony do posłuchu, wprawny organizator'**
  String get pochOpisPrzemyslowiec;

  /// No description provided for @pochNazwaPlenipotent.
  ///
  /// In pl, this message translates to:
  /// **'Plenipotent'**
  String get pochNazwaPlenipotent;

  /// No description provided for @pochOpisPlenipotent.
  ///
  /// In pl, this message translates to:
  /// **'zarządca dóbr rolnych, rozeznany i obeznany w finansach, nie unikający jednak fizycznej pracy'**
  String get pochOpisPlenipotent;

  /// No description provided for @pochNazwaSzlachcic.
  ///
  /// In pl, this message translates to:
  /// **'Szlachcic'**
  String get pochNazwaSzlachcic;

  /// No description provided for @pochOpisSzlachcic.
  ///
  /// In pl, this message translates to:
  /// **'dobrze urodzony i wykształcony przedstawiciel odwiecznej elity'**
  String get pochOpisSzlachcic;

  /// No description provided for @pochNazwaUczony.
  ///
  /// In pl, this message translates to:
  /// **'Uczony'**
  String get pochNazwaUczony;

  /// No description provided for @pochOpisUczony.
  ///
  /// In pl, this message translates to:
  /// **'specjalista od skomplikowanych dziedzin wiedzy, oczytany teoretyk'**
  String get pochOpisUczony;

  /// No description provided for @pochNazwaLekarz.
  ///
  /// In pl, this message translates to:
  /// **'Lekarz'**
  String get pochNazwaLekarz;

  /// No description provided for @pochOpisLekarz.
  ///
  /// In pl, this message translates to:
  /// **'znawca nowoczesnych sztuk, anatomii, farmacji i biologii'**
  String get pochOpisLekarz;

  /// No description provided for @pochNazwaDziedzic.
  ///
  /// In pl, this message translates to:
  /// **'Dziedzic'**
  String get pochNazwaDziedzic;

  /// No description provided for @pochOpisDziedzic.
  ///
  /// In pl, this message translates to:
  /// **'dobrze sytuowany właściciel majątku — obeznany w dworskich rozrywkach, polityce i retoryce'**
  String get pochOpisDziedzic;

  /// No description provided for @pochNazwaPolityk.
  ///
  /// In pl, this message translates to:
  /// **'Polityk'**
  String get pochNazwaPolityk;

  /// No description provided for @pochOpisPolityk.
  ///
  /// In pl, this message translates to:
  /// **'ambitny człowiek, wchodzący do wielkiej gry, przebiegły, bezwzględny i szanowany'**
  String get pochOpisPolityk;

  /// No description provided for @pochNazwaOficer.
  ///
  /// In pl, this message translates to:
  /// **'Oficer'**
  String get pochNazwaOficer;

  /// No description provided for @pochOpisOficer.
  ///
  /// In pl, this message translates to:
  /// **'ozdoba rodziny, adept królewskich akademii — sprawny żołnierz i wytrawny taktyk'**
  String get pochOpisOficer;

  /// No description provided for @pochNazwaFuksiarz.
  ///
  /// In pl, this message translates to:
  /// **'Fuksiarz'**
  String get pochNazwaFuksiarz;

  /// No description provided for @pochOpisFuksiarz.
  ///
  /// In pl, this message translates to:
  /// **'los jak dotąd zawsze się do niego uśmiechał, zaś z takim szczęściem ciężko nie być ciekawym świata'**
  String get pochOpisFuksiarz;

  /// No description provided for @postawaNazwaNieszczesliwieZakochany.
  ///
  /// In pl, this message translates to:
  /// **'Nieszczęśliwie zakochany'**
  String get postawaNazwaNieszczesliwieZakochany;

  /// No description provided for @postawaPytanieNieszczesliwieZakochany.
  ///
  /// In pl, this message translates to:
  /// **'ile jest gotów poświęcić dla miłości?'**
  String get postawaPytanieNieszczesliwieZakochany;

  /// No description provided for @postawaNazwaSpragnionyCzynu.
  ///
  /// In pl, this message translates to:
  /// **'Spragniony czynu'**
  String get postawaNazwaSpragnionyCzynu;

  /// No description provided for @postawaPytanieSpragnionyCzynu.
  ///
  /// In pl, this message translates to:
  /// **'czego szuka w wielkich dziełach?'**
  String get postawaPytanieSpragnionyCzynu;

  /// No description provided for @postawaNazwaUfnyOpatrznosci.
  ///
  /// In pl, this message translates to:
  /// **'Ufny Opatrzności'**
  String get postawaNazwaUfnyOpatrznosci;

  /// No description provided for @postawaPytanieUfnyOpatrznosci.
  ///
  /// In pl, this message translates to:
  /// **'jak daleko posunie się w swoim zaufaniu?'**
  String get postawaPytanieUfnyOpatrznosci;

  /// No description provided for @postawaNazwaZdystansowanyTworca.
  ///
  /// In pl, this message translates to:
  /// **'Zdystansowany twórca'**
  String get postawaNazwaZdystansowanyTworca;

  /// No description provided for @postawaPytanieZdystansowanyTworca.
  ///
  /// In pl, this message translates to:
  /// **'czemu ucieka od swego dzieła?'**
  String get postawaPytanieZdystansowanyTworca;

  /// No description provided for @postawaNazwaOdkrywcaNieznanego.
  ///
  /// In pl, this message translates to:
  /// **'Odkrywca nieznanego'**
  String get postawaNazwaOdkrywcaNieznanego;

  /// No description provided for @postawaPytanieOdkrywcaNieznanego.
  ///
  /// In pl, this message translates to:
  /// **'dlaczego interesuje go świat?'**
  String get postawaPytanieOdkrywcaNieznanego;

  /// No description provided for @postawaNazwaZbiegZPrzeszlosci.
  ///
  /// In pl, this message translates to:
  /// **'Zbieg z przeszłości'**
  String get postawaNazwaZbiegZPrzeszlosci;

  /// No description provided for @postawaPytanieZbiegZPrzeszlosci.
  ///
  /// In pl, this message translates to:
  /// **'co zmusiło go do ucieczki?'**
  String get postawaPytanieZbiegZPrzeszlosci;

  /// No description provided for @postawaNazwaOdkrywcaTradycji.
  ///
  /// In pl, this message translates to:
  /// **'Odkrywca tradycji'**
  String get postawaNazwaOdkrywcaTradycji;

  /// No description provided for @postawaPytanieOdkrywcaTradycji.
  ///
  /// In pl, this message translates to:
  /// **'dlaczego ceni związek z historią?'**
  String get postawaPytanieOdkrywcaTradycji;

  /// No description provided for @postawaNazwaEzoteryk.
  ///
  /// In pl, this message translates to:
  /// **'Ezoteryk'**
  String get postawaNazwaEzoteryk;

  /// No description provided for @postawaPytanieEzoteryk.
  ///
  /// In pl, this message translates to:
  /// **'jakich tajemnic poszukuje w innym świecie?'**
  String get postawaPytanieEzoteryk;

  /// No description provided for @postawaNazwaBadaczNatury.
  ///
  /// In pl, this message translates to:
  /// **'Badacz natury'**
  String get postawaNazwaBadaczNatury;

  /// No description provided for @postawaPytanieBadaczNatury.
  ///
  /// In pl, this message translates to:
  /// **'jakie niepokoje kryje pośród przyrody?'**
  String get postawaPytanieBadaczNatury;

  /// No description provided for @postawaNazwaDandys.
  ///
  /// In pl, this message translates to:
  /// **'Dandys'**
  String get postawaNazwaDandys;

  /// No description provided for @postawaPytanieDandys.
  ///
  /// In pl, this message translates to:
  /// **'co ukrywa za piękną powierzchownością?'**
  String get postawaPytanieDandys;

  /// No description provided for @postawaNazwaMedium.
  ///
  /// In pl, this message translates to:
  /// **'Medium'**
  String get postawaNazwaMedium;

  /// No description provided for @postawaPytanieMedium.
  ///
  /// In pl, this message translates to:
  /// **'dlaczego duchy się z nim kontaktują?'**
  String get postawaPytanieMedium;

  /// No description provided for @postawaNazwaZatrwozonyObserwator.
  ///
  /// In pl, this message translates to:
  /// **'Zatrwożony obserwator'**
  String get postawaNazwaZatrwozonyObserwator;

  /// No description provided for @postawaPytanieZatrwozonyObserwator.
  ///
  /// In pl, this message translates to:
  /// **'co w świecie go przeraża?'**
  String get postawaPytanieZatrwozonyObserwator;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
