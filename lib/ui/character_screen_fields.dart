part of 'character_screen.dart';

/// Builders for the fixed-height blocks of the character sheet.
extension _CharacterFields on CharacterScreen {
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
}
