import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/dialogs.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/history_sheet.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/print_sheet.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

part 'character_screen_actions.dart';
part 'character_screen_fields.dart';

/// The whole character on one screen. It scrolls only where 44 px targets
/// leave no room: a very small phone or window, or big text.
///
/// Everything whose length is unbounded (usługi, romanse, notatki) shows as
/// a one-line [SummaryRow] that opens a sheet, so the layout has a fixed
/// height no matter how much the character accumulates.
class CharacterScreen extends StatelessWidget {
  /// Creates the sheet for character [id] backed by [state].
  const CharacterScreen({
    required this.state,
    required this.id,
    super.key,
    this.printer = defaultPdfPrinter,
  });

  /// Globalny stan aplikacji.
  final AppState state;

  /// Identyfikator wyświetlanej postaci.
  final String id;

  /// Sposób oddania PDF-a do druku; podmieniany w testach.
  final PdfPrinter printer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Opening a sheet is what "last used" means; recorded outside the
    // history so it never shows up as a change or breaks undo.
    unawaited(state.setLastCharacter(id));
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final r = state.recordOf(id);
        final c = r.current;
        return AppPage(
          name: c.name.isEmpty ? l.unnamed : c.name,
          body: SafeArea(
            // Scrolls only when the sheet cannot fit: a very small window or
            // big text (WCAG 1.4.4 and 1.4.10).
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _tozsamosc(context, l, c),
                          const Divider(height: 8),
                          _wspolczynniki(l, c),
                          _zasoby(l, c),
                          const Divider(height: 8),
                          ..._ekwipunek(context, l, c),
                          const Divider(height: 8),
                          _podsumowania(context, l, c),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _stany(context, l, c),
                          // Start-aligned: the end corner is free for the
                          // back button that a window and the web get.
                          _przyciski(context, l, r),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
