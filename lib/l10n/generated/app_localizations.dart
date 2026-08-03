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

  /// No description provided for @occupiedPoints.
  ///
  /// In pl, this message translates to:
  /// **'Zajęte punkty: {x}'**
  String occupiedPoints(Object x);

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
  /// **'Koszt (WG)'**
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
  /// **'Usługa dodana: {nazwa} ({koszt} WG)'**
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
