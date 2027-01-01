part of 'character_screen.dart';

/// What the sheet shows for a table pick: the rulebook entry, the typed
/// text, or a dash.
String _wybor(String? nazwa, String tekst) =>
    nazwa ?? (tekst.isEmpty ? kPusto : tekst);

/// Builders for the fixed-height blocks of the character sheet.
extension _CharacterFields on CharacterScreen {
  /// Pochodzenie and Poziom share a row; the Postawy get a whole one, as an
  /// advanced character has several.
  Widget _tozsamosc(BuildContext context, AppLocalizations l, Character c) =>
      Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _imie(context, l, c.name),
                    _chipPole(
                      context,
                      stringFieldGlyph(StringField.pochodzenie),
                      l.pochodzenie,
                      _wybor(
                        c.pochodzenieId == null
                            ? null
                            : pochodzenieNazwa(l, c.pochodzenieId!),
                        c.pochodzenie,
                      ),
                      () => unawaited(_editPochodzenie(context, l, c)),
                    ),
                  ],
                ),
              ),
              _cell(l, IntField.poziom, c.poziom),
            ],
          ),
          _chipPole(
            context,
            stringFieldGlyph(StringField.postawa),
            l.postawy,
            _wybor(null, postawyNazwy(l, c.postawyId, c.postawa).join(', ')),
            () => unawaited(
              _showSheet(context, PostawySheet(state: state, id: id)),
            ),
          ),
        ],
      );

  /// The name, or a glyph when the character has none.
  Widget _imie(BuildContext context, AppLocalizations l, String name) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: name.isEmpty
            ? Icon(Icons.person_outline, semanticLabel: l.unnamed)
            : ContentText(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
      );

  Widget _chipPole(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return AppTap(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: 20,
              semanticLabel: label,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ContentText(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  StatCell _cell(
    AppLocalizations l,
    IntField pole,
    int value, {
    String suffix = '',
  }) => StatCell(
    icon: intFieldGlyph(pole),
    label: intFieldLabel(l, pole),
    value: value,
    suffix: suffix,
    onMinus: () => unawaited(state.adjustInt(id, pole, -1)),
    onPlus: () => unawaited(state.adjustInt(id, pole, 1)),
  );

  /// Four cells in one row where each has room for its two 44 px buttons,
  /// else two rows of two (a phone).
  Widget _czworka(List<Widget> cells) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= 560
        ? Row(children: cells)
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(children: cells.sublist(0, 2)),
              Row(children: cells.sublist(2)),
            ],
          ),
  );

  Widget _wspolczynniki(AppLocalizations l, Character c) => _czworka(<Widget>[
    _cell(l, IntField.cialo, c.cialo),
    _cell(l, IntField.rozum, c.rozum),
    _cell(l, IntField.wola, c.wola),
    _cell(l, IntField.fama, c.fama),
  ]);

  Widget _zasoby(AppLocalizations l, Character c) => _czworka(<Widget>[
    _cell(l, IntField.ochr, c.ochr, suffix: '/${c.ochrMax}'),
    _cell(l, IntField.ochrMax, c.ochrMax),
    _cell(l, IntField.pp, c.pp, suffix: '/${Character.maxPP}'),
    _cell(
      l,
      IntField.wiarygodnosc,
      c.wiarygodnosc,
      suffix: '/${Character.maxWiarygodnosc}',
    ),
  ]);

  List<Widget> _ekwipunek(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => <Widget>[
    for (var i = 0; i < Character.slotyEkwipunku; i++)
      _slot(context, l, i, c.ekwipunek[i]),
    SummaryRow(
      icon: stringFieldGlyph(StringField.ekwipunekNotes),
      label: l.pozaSlotami,
      onTap: () => unawaited(
        _editText(
          context,
          l,
          StringField.ekwipunekNotes,
          l.pozaSlotami,
          c.ekwipunekNotes,
        ),
      ),
      child: ContentText(c.ekwipunekNotes.isEmpty ? kPusto : c.ekwipunekNotes),
    ),
  ];

  Widget _slot(
    BuildContext context,
    AppLocalizations l,
    int i,
    EkwipunekSlot s,
  ) {
    final theme = Theme.of(context);
    return AppTap(
      key: ValueKey<String>('slot-$i'),
      onTap: () => unawaited(_editSlot(context, l, i, s)),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          // The roll button is 44 px high on its own.
          vertical: s.bron ? 0 : 3,
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 32,
              child: Text(
                '${i + 1}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: ContentText(
                s.pusty ? kPusto : s.nazwa,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: s.pusty ? theme.colorScheme.onSurfaceVariant : null,
                ),
              ),
            ),
            if (s.pancerz > 0) ...<Widget>[
              Icon(
                kPancerzGlyph,
                size: 16,
                semanticLabel: l.pancerz,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(
                pancerzLabel(s.pancerz),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (s.bron) ...<Widget>[
              if (s.palna)
                Tooltip(
                  message: l.tooltip_firearm,
                  child: Icon(
                    kPalnaGlyph,
                    size: 16,
                    semanticLabel: l.bronPalnaSemantic,
                    color: theme.colorScheme.primary,
                  ),
                ),
              const SizedBox(width: 4),
              Text(
                koscLabel(l, s.kosc!.scianki),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Tooltip(
                message: l.tooltip_roll,
                child: AppTap(
                  onTap: () => unawaited(_rollObrazenia(context, l, i)),
                  child: SizedBox.square(
                    dimension: 44,
                    child: Icon(
                      kRollGlyph,
                      size: 18,
                      semanticLabel: l.rzutObrazenSemantic,
                    ),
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
