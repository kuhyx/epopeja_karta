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

  Widget _tozsamosc(BuildContext context, AppLocalizations l, Character c) =>
      Row(
        children: <Widget>[
          Expanded(
            child: _chipPole(
              context,
              l.pochodzenie,
              pochodzenieTekst(l, c),
              () => unawaited(_editPochodzenie(context, l, c)),
            ),
          ),
          Expanded(
            child: _chipPole(
              context,
              l.postawa,
              postawaTekst(l, c),
              () => unawaited(_editPostawa(context, l, c)),
            ),
          ),
        ],
      );

  Widget _chipPole(
    BuildContext context,
    String label,
    String value,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _wspolczynniki(AppLocalizations l, Character c) => Row(
    children: <Widget>[
      for (final e in <IntField, int>{
        IntField.cialo: c.cialo,
        IntField.rozum: c.rozum,
        IntField.wola: c.wola,
        IntField.fama: c.fama,
      }.entries)
        StatCell(
          label: intFieldLabel(l, e.key),
          value: e.value,
          onMinus: () => unawaited(state.adjustInt(id, e.key, -1)),
          onPlus: () => unawaited(state.adjustInt(id, e.key, 1)),
        ),
    ],
  );

  Widget _zasoby(AppLocalizations l, Character c) => Row(
    children: <Widget>[
      StatCell(
        label: intFieldLabel(l, IntField.ochr),
        value: c.ochr,
        suffix: '/${c.ochrMax}',
        onMinus: () => unawaited(state.adjustInt(id, IntField.ochr, -1)),
        onPlus: () => unawaited(state.adjustInt(id, IntField.ochr, 1)),
      ),
      StatCell(
        label: intFieldLabel(l, IntField.ochrMax),
        value: c.ochrMax,
        onMinus: () => unawaited(state.adjustInt(id, IntField.ochrMax, -1)),
        onPlus: () => unawaited(state.adjustInt(id, IntField.ochrMax, 1)),
      ),
      StatCell(
        label: intFieldLabel(l, IntField.pp),
        value: c.pp,
        suffix: '/${Character.maxPP}',
        onMinus: () => unawaited(state.adjustInt(id, IntField.pp, -1)),
        onPlus: () => unawaited(state.adjustInt(id, IntField.pp, 1)),
      ),
      StatCell(
        label: intFieldLabel(l, IntField.wiarygodnosc),
        value: c.wiarygodnosc,
        suffix: '/${Character.maxWiarygodnosc}',
        onMinus: () =>
            unawaited(state.adjustInt(id, IntField.wiarygodnosc, -1)),
        onPlus: () => unawaited(state.adjustInt(id, IntField.wiarygodnosc, 1)),
      ),
    ],
  );

  List<Widget> _ekwipunek(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => <Widget>[
    for (var i = 0; i < Character.slotyEkwipunku; i++)
      _slot(context, l, i, c.ekwipunek[i]),
    SummaryRow(
      label: l.pozaSlotami,
      value: c.ekwipunekNotes.isEmpty ? l.brak : c.ekwipunekNotes,
      onTap: () => unawaited(
        _editText(
          context,
          l,
          StringField.ekwipunekNotes,
          l.pozaSlotami,
          c.ekwipunekNotes,
        ),
      ),
    ),
  ];

  Widget _slot(
    BuildContext context,
    AppLocalizations l,
    int i,
    EkwipunekSlot s,
  ) {
    final theme = Theme.of(context);
    return InkWell(
      key: ValueKey<String>('slot-$i'),
      onTap: () => unawaited(_editSlot(context, l, i, s)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 20,
              child: Text(
                '${i + 1}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Text(
                s.pusty ? l.pustySlot : s.nazwa,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: s.pusty ? theme.colorScheme.onSurfaceVariant : null,
                ),
              ),
            ),
            if (s.bron) ...<Widget>[
              Text(
                koscLabel(l, s.kosc!.scianki),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Tooltip(
                message: l.rzutObrazen,
                child: InkResponse(
                  radius: 18,
                  onTap: () => unawaited(_rollObrazenia(context, l, i)),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Icon(Icons.casino_outlined, size: 18),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _podsumowania(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => Column(
    children: <Widget>[
      SummaryRow(
        label: l.sekcjaUslugi,
        value: l.uslugiPodsumowanie(
          '${c.uslugi.length}',
          '${c.zajetaWiarygodnosc}',
          l.skrotWiarygodnosc,
        ),
        onTap: () => unawaited(
          _showSheet(context, UslugiSheet(state: state, id: id)),
        ),
      ),
      SummaryRow(
        label: l.sekcjaRomanse,
        value: c.romanse.isEmpty
            ? l.brak
            : l.romansePodsumowanie(
                '${c.romanse.length}',
                '${c.romanse.first.obiekt} '
                    '(${koscLabel(l, c.romanse.first.uczucieBG.kosc)})',
              ),
        onTap: () => unawaited(
          _showSheet(context, RomanseSheet(state: state, id: id)),
        ),
      ),
      SummaryRow(
        label: l.sekcjaNotatki,
        value: c.notatki.isEmpty ? l.brak : c.notatki,
        onTap: () => unawaited(
          _editText(
            context,
            l,
            StringField.notatki,
            l.sekcjaNotatki,
            c.notatki,
            multiline: true,
          ),
        ),
      ),
    ],
  );

  Widget _stany(BuildContext context, AppLocalizations l, Character c) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: <Widget>[
            for (final s in Stan.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: FilterChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                    label: Text(
                      stanLabel(l, s),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    selected: c.stany.contains(s),
                    onSelected: (_) => unawaited(state.toggleStan(id, s)),
                  ),
                ),
              ),
          ],
        ),
      );

  Future<void> _showSheet(BuildContext context, Widget child) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => child,
      );

  Future<void> _editText(
    BuildContext context,
    AppLocalizations l,
    StringField pole,
    String label,
    String value, {
    bool multiline = false,
  }) async {
    final result = await showTextEditDialog(
      context,
      title: label,
      initial: value,
      cancelLabel: l.cancel,
      saveLabel: l.save,
      multiline: multiline,
    );
    if (result == null) return;
    await state.setText(id, pole, result);
  }

  Future<void> _editPochodzenie(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) async {
    final result = await showPochodzeniePicker(context, l, c);
    if (result == null) return;
    await state.setPochodzenie(id, result.$1, result.$2);
  }

  Future<void> _editPostawa(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) async {
    final result = await showPostawaPicker(context, l, c);
    if (result == null) return;
    await state.setPostawa(id, result.$1, result.$2);
  }

  Future<void> _editSlot(
    BuildContext context,
    AppLocalizations l,
    int slot,
    EkwipunekSlot wartosc,
  ) async {
    final result = await showDialog<(String, KoscBroni?, bool)>(
      context: context,
      builder: (context) =>
          EkwipunekSlotDialog(l: l, slot: slot, wartosc: wartosc),
    );
    if (result == null) return;
    await state.setEkwipunekSlot(id, slot, result.$1);
    await state.setBron(id, slot, kosc: result.$2, palna: result.$3);
  }

  Future<void> _rollObrazenia(
    BuildContext context,
    AppLocalizations l,
    int slot,
  ) async {
    final result = await state.rzutObrazen(id, slot);
    if (!context.mounted) return;
    await showInfoDialog(
      context,
      l,
      title: l.rzutObrazen,
      body: [
        l.obrazenia(koscLabel(l, result.kosc.scianki), '${result.wynik}'),
        if (result.palna) l.bronPalnaUwaga,
      ].join('\n\n'),
    );
  }

  Future<void> _print(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) async {
    final ok = await printSheet(l, c, printer: printer);
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l.printFailed)));
  }

  Future<void> _showHistory(
    BuildContext context,
    AppLocalizations l,
    CharacterRecord r,
  ) {
    final entries = r.wersje.reversed.toList();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SectionSheet(
        title: l.historyTitle,
        child: ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, i) {
            final w = entries[i];
            final j = r.wersje.length - 1 - i;
            final isCurrent = j == r.kursor;
            return ListTile(
              leading: Icon(
                isCurrent
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(describeChange(l, w)),
              subtitle: Text(formatCzas(w.czas)),
              trailing: isCurrent
                  ? null
                  : TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        unawaited(state.restore(id, j));
                      },
                      child: Text(l.restore),
                    ),
            );
          },
        ),
      ),
    );
  }
}
