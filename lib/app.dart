import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/character_list_screen.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget: wires localisation and theming around the character list.
class EpopejaApp extends StatelessWidget {
  /// Creates the app backed by [state]. [locale] overrides the UI language;
  /// without it the app is Polish, whatever the system says.
  const EpopejaApp({required this.state, super.key, this.locale});

  /// Globalny stan aplikacji.
  final AppState state;

  /// Wymuszony język interfejsu; `null` = [domyslnyJezyk].
  final Locale? locale;

  /// Język interfejsu, gdy nie wymuszono innego.
  ///
  /// Celowo **nie** podążamy za językiem systemu. To karta do polskiego
  /// podręcznika, prowadzona przy stole razem z nim; angielski jest
  /// dostępny, ale to polska wersja jest tą, którą się gra.
  static const Locale domyslnyJezyk = Locale('pl');

  /// material_ui ships its own MaterialLocalizations type, so its delegates
  /// replace the flutter_localizations ones that the generated
  /// `AppLocalizations.localizationsDelegates` lists.
  static const List<LocalizationsDelegate<dynamic>> delegaty = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    theme: buildLightTheme(),
    darkTheme: buildDarkTheme(),
    locale: locale ?? domyslnyJezyk,
    localizationsDelegates: delegaty,
    supportedLocales: AppLocalizations.supportedLocales,
    // No `home:` — WidgetsApp asserts that it cannot coexist with
    // onGenerateInitialRoutes, and the initial *stack* is the whole point.
    onGenerateRoute: (_) => _lista(),
    onGenerateInitialRoutes: (_) => _startowyStos(),
  );

  Route<void> _lista() => MaterialPageRoute<void>(
    builder: (_) => CharacterListScreen(state: state),
  );

  /// Opens straight onto the last used character, with the list underneath.
  ///
  /// The list has to be *below* it rather than replaced: otherwise Back
  /// leaves the app instead of showing the other characters.
  List<Route<void>> _startowyStos() {
    final ostatnia = state.lastCharacterId;
    return <Route<void>>[
      _lista(),
      if (ostatnia != null)
        MaterialPageRoute<void>(
          builder: (_) => CharacterScreen(state: state, id: ostatnia),
        ),
    ];
  }
}
