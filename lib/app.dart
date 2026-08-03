import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/character_list_screen.dart';
import 'package:flutter/material.dart';

/// Motyw ze wspólnego `unified-design-system` — ta sama paleta co w
/// pozostałych aplikacjach i ten sam akcent co glif ikony (`#B8862E`).
/// `onPrimary`/`onError` to `on-fill` (ciemny), nie jasny `onSurface`:
/// każdy wypełniony kolor semantyczny ma za mały kontrast z niemal białym.
const ColorScheme _scheme = ColorScheme.dark(
  surface: Color(0xFF211D1B),
  surfaceContainerHighest: Color(0xFF38312E),
  onSurface: Color(0xFFECEAE9),
  onSurfaceVariant: Color(0xFFAAA09A),
  outline: Color(0xFF463E3A),
  primary: Color(0xFFB8862E),
  onPrimary: Color(0xFF211D1B),
  error: Color(0xFFE2585F),
  onError: Color(0xFF211D1B),
);

/// Root widget: wires localisation and theming around the character list.
class EpopejaApp extends StatelessWidget {
  /// Creates the app backed by [state]. [locale] pins the UI language and
  /// exists only so widget tests can run deterministically in one locale.
  const EpopejaApp({required this.state, super.key, this.locale});

  /// Globalny stan aplikacji.
  final AppState state;

  /// Wymuszony język interfejsu (używany tylko w testach).
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    theme: ThemeData(useMaterial3: true, colorScheme: _scheme),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: CharacterListScreen(state: state),
  );
}
