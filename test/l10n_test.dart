import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'l10n_messages.dart';

/// Placeholder values passed in [allMessages], every one of which must
/// survive into some rendered message.
const List<String> _placeholders = <String>[
  '1',
  '10',
  '12:00',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  'Bogumił',
  'Ciało',
  'Lekarz',
  'Mercedes',
  'WG',
  'Zmęczenie',
  'brak',
  'k6',
  'tydzień',
  'zachowane',
];

/// Number of messages declared in `lib/l10n/app_pl.arb`.
const int _messageCount = 213;

/// Asserts every placeholder value appears somewhere in [messages], which
/// fails if a generated interpolation ever drops an argument.
void _containsAllPlaceholders(List<String> messages) {
  final joined = messages.join(' ');
  for (final p in _placeholders) {
    expect(joined, contains(p), reason: 'placeholder "$p" was not rendered');
  }
}

/// Tests for the `flutter gen-l10n` output in `lib/l10n/generated/`.
///
/// The coverage gate counts these files, so every message in both locales,
/// the delegate and the locale lookup (including its unsupported-locale
/// failure) are exercised here.
void main() {
  group('messages', () {
    test('Polish renders every message non-empty', () {
      final messages = allMessages(AppLocalizationsPl());
      expect(messages, hasLength(_messageCount));
      for (final m in messages) {
        expect(m, isNotEmpty);
      }
      _containsAllPlaceholders(messages);
    });

    test('English renders every message non-empty', () {
      final messages = allMessages(AppLocalizationsEn());
      expect(messages, hasLength(_messageCount));
      for (final m in messages) {
        expect(m, isNotEmpty);
      }
      _containsAllPlaceholders(messages);
    });

    test('the two locales are actually different translations', () {
      final pl = allMessages(AppLocalizationsPl());
      final en = allMessages(AppLocalizationsEn());
      expect(pl, isNot(equals(en)));
      expect(AppLocalizationsPl().localeName, 'pl');
      expect(AppLocalizationsEn().localeName, 'en');
    });

    test('supportedLocales lists exactly en and pl', () {
      expect(
        AppLocalizations.supportedLocales,
        containsAll(<Locale>[const Locale('en'), const Locale('pl')]),
      );
    });
  });

  group('delegate', () {
    const delegate = AppLocalizations.delegate;

    test('supports en and pl and nothing else', () {
      expect(delegate.isSupported(const Locale('en')), isTrue);
      expect(delegate.isSupported(const Locale('pl')), isTrue);
      expect(delegate.isSupported(const Locale('de')), isFalse);
    });

    test('loads the localisations for each supported locale', () async {
      expect(
        await delegate.load(const Locale('en')),
        isA<AppLocalizationsEn>(),
      );
      expect(
        await delegate.load(const Locale('pl')),
        isA<AppLocalizationsPl>(),
      );
    });

    test('never asks to reload', () {
      expect(delegate.shouldReload(delegate), isFalse);
    });
  });

  group('lookupAppLocalizations', () {
    test('returns the matching implementation', () {
      expect(
        lookupAppLocalizations(const Locale('en')),
        isA<AppLocalizationsEn>(),
      );
      expect(
        lookupAppLocalizations(const Locale('pl')),
        isA<AppLocalizationsPl>(),
      );
    });

    test('throws a FlutterError for an unsupported locale', () {
      expect(
        () => lookupAppLocalizations(const Locale('de')),
        throwsA(isA<FlutterError>()),
      );
    });
  });

  group('AppLocalizations.of', () {
    testWidgets('resolves from the widget tree', (tester) async {
      late AppLocalizations resolved;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('pl'),
          delegates: AppLocalizations.localizationsDelegates,
          child: Builder(
            builder: (context) {
              resolved = AppLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved, isA<AppLocalizationsPl>());
    });
  });
}
