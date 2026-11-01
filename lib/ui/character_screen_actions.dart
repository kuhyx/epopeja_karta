part of 'character_screen.dart';

/// Summary rows, state chips and the dialogs/sheets they open.
extension _CharacterActions on CharacterScreen {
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
        onTap: () =>
            unawaited(_showSheet(context, UslugiSheet(state: state, id: id))),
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
        onTap: () =>
            unawaited(_showSheet(context, RomanseSheet(state: state, id: id))),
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
