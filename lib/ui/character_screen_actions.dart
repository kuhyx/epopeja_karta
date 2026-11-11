part of 'character_screen.dart';

/// Summary rows, state chips and the dialogs/sheets they open.
extension _CharacterActions on CharacterScreen {
  Widget _podsumowania(BuildContext context, AppLocalizations l, Character c) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final pierwszy = c.romanse.isEmpty ? null : c.romanse.first;
    return Column(
      children: <Widget>[
        SummaryRow(
          icon: kUslugiGlyph,
          label: l.sekcjaUslugi,
          onTap: () =>
              unawaited(_showSheet(context, UslugiSheet(state: state, id: id))),
          child: Row(
            children: <Widget>[
              Text('${c.uslugi.length}  '),
              GlyphValue(
                icon: intFieldGlyph(IntField.wiarygodnosc),
                semanticLabel: l.skrotWiarygodnosc,
                value: '${c.zajetaWiarygodnosc}',
                style: style,
              ),
            ],
          ),
        ),
        SummaryRow(
          icon: kRomanseGlyph,
          label: l.sekcjaRomanse,
          onTap: () => unawaited(
            _showSheet(context, RomanseSheet(state: state, id: id)),
          ),
          child: pierwszy == null
              ? const Text(kPusto)
              : Row(
                  children: <Widget>[
                    Text('${c.romanse.length}  '),
                    Flexible(
                      child: ContentText(
                        pierwszy.obiekt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('  ${koscLabel(l, pierwszy.uczucieBG.kosc)}'),
                  ],
                ),
        ),
        SummaryRow(
          icon: stringFieldGlyph(StringField.notatki),
          label: l.sekcjaNotatki,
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
          child: ContentText(c.notatki.isEmpty ? kPusto : c.notatki),
        ),
      ],
    );
  }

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
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          stanGlyph(s),
                          size: 18,
                          semanticLabel: stanLabel(l, s),
                        ),
                        Icon(intFieldGlyph(_hamuje(s)), size: 14),
                      ],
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
      l,
      icon: stringFieldGlyph(pole),
      label: label,
      initial: value,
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
      icon: kRollGlyph,
      label: l.rzutObrazen,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(koscLabel(l, result.kosc.scianki)),
          bigNumber(context, '${result.wynik}'),
          if (result.palna) Icon(kPalnaGlyph, semanticLabel: l.bronPalna),
        ],
      ),
    );
  }

  Future<void> _print(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) async {
    final ok = await printSheet(l, c, printer: printer);
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Icon(
          Icons.print_disabled_outlined,
          semanticLabel: l.printFailed,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  Future<void> _showHistory(
    BuildContext context,
    AppLocalizations l,
    CharacterRecord r,
  ) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => HistorySheet(
      l: l,
      record: r,
      onRestore: (j) => unawaited(state.restore(id, j)),
    ),
  );
}

/// The Współczynnik a Stan hinders, shown beside its glyph.
IntField _hamuje(Stan s) => switch (s) {
  Stan.zmeczenie => IntField.cialo,
  Stan.rozkojarzenie => IntField.rozum,
  Stan.poruszenie => IntField.wola,
};
