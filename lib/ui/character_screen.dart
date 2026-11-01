import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/dialogs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/print_sheet.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/material.dart';

part 'character_screen_actions.dart';
part 'character_screen_fields.dart';

/// The whole character on one screen — deliberately **not** scrollable.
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
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 8,
            title: Text(c.name.isEmpty ? l.unnamed : c.name),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.print_outlined),
                tooltip: l.printTooltip,
                onPressed: () => unawaited(_print(context, l, c)),
              ),
              IconButton(
                icon: const Icon(Icons.undo),
                tooltip: l.undoTooltip,
                onPressed: r.canUndo ? () => unawaited(state.undo(id)) : null,
              ),
              IconButton(
                icon: const Icon(Icons.redo),
                tooltip: l.redoTooltip,
                onPressed: r.canRedo ? () => unawaited(state.redo(id)) : null,
              ),
              IconButton(
                icon: const Icon(Icons.history),
                tooltip: l.historyTooltip,
                onPressed: () => unawaited(_showHistory(context, l, r)),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _tozsamosc(context, l, c),
                SectionHeader(l.sekcjaWspolczynniki),
                _wspolczynniki(l, c),
                SectionHeader(l.sekcjaZasoby),
                _zasoby(l, c),
                SectionHeader(l.sekcjaEkwipunek),
                ..._ekwipunek(context, l, c),
                const Divider(height: 8),
                _podsumowania(context, l, c),
                const Spacer(),
                SectionHeader(l.sekcjaStany),
                _stany(context, l, c),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
