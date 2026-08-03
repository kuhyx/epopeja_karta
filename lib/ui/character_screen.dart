import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/labels.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/material.dart';

const String _pustySlot = '— puste —';

/// Full editable sheet for one character: identity, Współczynniki,
/// Zasoby, Stany, Ekwipunek, Usługi, Romanse and Notatki, plus
/// undo/redo and a browsable change history.
class CharacterScreen extends StatelessWidget {
  /// Creates the sheet for character [id] backed by [state].
  const CharacterScreen({required this.state, required this.id, super.key});

  /// Globalny stan aplikacji.
  final AppState state;

  /// Identyfikator wyświetlanej postaci.
  final String id;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final r = state.recordOf(id);
        final c = r.current;
        return Scaffold(
          appBar: AppBar(
            title: Text(c.name.isEmpty ? l.unnamed : c.name),
            actions: <Widget>[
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
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: _sections(context, l, c),
          ),
        );
      },
    );
  }

  List<Widget> _sections(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => <Widget>[
    _textTile(context, l, StringField.name, kImie, c.name),
    _textTile(
      context,
      l,
      StringField.pochodzenie,
      kPochodzenie,
      c.pochodzenie,
    ),
    _textTile(context, l, StringField.postawa, kPostawa, c.postawa),
    const SectionHeader(kSekcjaWspolczynniki),
    ..._wspolczynniki(c),
    const SectionHeader(kSekcjaZasoby),
    ..._zasoby(l, c),
    const SectionHeader(kSekcjaStany),
    _stany(c),
    const SectionHeader(kSekcjaEkwipunek),
    ..._ekwipunek(context, l, c),
    const SectionHeader(kSekcjaUslugi),
    ..._uslugi(context, l, c),
    const SectionHeader(kSekcjaRomanse),
    ..._romanse(context, l, c),
    const SectionHeader(kSekcjaNotatki),
    _textTile(
      context,
      l,
      StringField.notatki,
      kSekcjaNotatki,
      c.notatki,
      multiline: true,
    ),
  ];

  List<Widget> _wspolczynniki(Character c) {
    final wartosci = <IntField, int>{
      IntField.cialo: c.cialo,
      IntField.rozum: c.rozum,
      IntField.wola: c.wola,
      IntField.fama: c.fama,
    };
    return <Widget>[
      for (final e in wartosci.entries)
        StepperRow(
          label: intFieldLabel(e.key),
          value: e.value,
          onMinus: () => unawaited(state.adjustInt(id, e.key, -1)),
          onPlus: () => unawaited(state.adjustInt(id, e.key, 1)),
        ),
    ];
  }

  List<Widget> _zasoby(AppLocalizations l, Character c) => <Widget>[
    StepperRow(
      label: intFieldLabel(IntField.ochr),
      value: c.ochr,
      suffix: ' / ${c.ochrMax}',
      onMinus: () => unawaited(state.adjustInt(id, IntField.ochr, -1)),
      onPlus: () => unawaited(state.adjustInt(id, IntField.ochr, 1)),
    ),
    StepperRow(
      label: intFieldLabel(IntField.ochrMax),
      value: c.ochrMax,
      onMinus: () => unawaited(state.adjustInt(id, IntField.ochrMax, -1)),
      onPlus: () => unawaited(state.adjustInt(id, IntField.ochrMax, 1)),
    ),
    StepperRow(
      label: intFieldLabel(IntField.pp),
      value: c.pp,
      suffix: ' / ${Character.maxPP}',
      onMinus: () => unawaited(state.adjustInt(id, IntField.pp, -1)),
      onPlus: () => unawaited(state.adjustInt(id, IntField.pp, 1)),
    ),
    StepperRow(
      label: intFieldLabel(IntField.wiarygodnosc),
      value: c.wiarygodnosc,
      suffix: ' / ${Character.maxWiarygodnosc}',
      onMinus: () => unawaited(state.adjustInt(id, IntField.wiarygodnosc, -1)),
      onPlus: () => unawaited(state.adjustInt(id, IntField.wiarygodnosc, 1)),
    ),
    ListTile(title: Text(l.occupiedPoints(c.zajetaWiarygodnosc))),
  ];

  Widget _stany(Character c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Wrap(
      spacing: 8,
      children: <Widget>[
        for (final s in Stan.values)
          FilterChip(
            label: Text(stanLabel(s)),
            selected: c.stany.contains(s),
            onSelected: (_) => unawaited(state.toggleStan(id, s)),
          ),
      ],
    ),
  );

  List<Widget> _ekwipunek(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => <Widget>[
    for (var i = 0; i < Character.slotyEkwipunku; i++)
      ListTile(
        title: Text('$kSekcjaEkwipunek ${i + 1}'),
        subtitle: Text(
          c.ekwipunek[i].isEmpty ? _pustySlot : c.ekwipunek[i],
        ),
        onTap: () => unawaited(_editSlot(context, l, i, c.ekwipunek[i])),
      ),
    _textTile(
      context,
      l,
      StringField.ekwipunekNotes,
      kPozaSlotami,
      c.ekwipunekNotes,
      multiline: true,
    ),
  ];

  List<Widget> _uslugi(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => <Widget>[
    for (final u in c.uslugi)
      ListTile(
        title: Text(u.nazwa),
        subtitle: Text('${u.koszt} WG · ${okresLabel(u.okres)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (u.okres != OkresUslugi.stala)
              IconButton(
                icon: const Icon(Icons.casino_outlined),
                tooltip: kTestWG,
                onPressed: () => unawaited(_testWG(context, l, u)),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => unawaited(state.removeUsluga(id, u.id)),
            ),
          ],
        ),
      ),
    ListTile(
      leading: const Icon(Icons.add),
      title: Text(l.addUsluga),
      onTap: () => unawaited(_addUsluga(context, l)),
    ),
  ];

  List<Widget> _romanse(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) => <Widget>[
    for (final r in c.romanse)
      Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          children: <Widget>[
            ListTile(
              title: Text(r.obiekt),
              subtitle: Text(
                '${uczucieLabel(r.uczucieBG)} · '
                '${uczucieObiektuLabel(r.uczucieObiektu)}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => unawaited(state.removeRomans(id, r.id)),
              ),
            ),
            Row(
              children: <Widget>[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => unawaited(
                    state.adjustUczucieObiektu(id, r.id, -1),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => unawaited(
                    state.adjustUczucieObiektu(id, r.id, 1),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.casino_outlined),
                  tooltip: l.rollFeeling,
                  onPressed: () => unawaited(_rollUczucie(context, l, r)),
                ),
                if (r.wzajemnosc)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Chip(label: Text(kWzajemnosc)),
                  ),
              ],
            ),
          ],
        ),
      ),
    ListTile(
      leading: const Icon(Icons.add),
      title: Text(l.addRomans),
      onTap: () => unawaited(_addRomans(context, l)),
    ),
  ];

  Widget _textTile(
    BuildContext context,
    AppLocalizations l,
    StringField pole,
    String label,
    String value, {
    bool multiline = false,
  }) => ListTile(
    title: Text(label),
    subtitle: Text(value.isEmpty ? '—' : value),
    onTap: () =>
        unawaited(_editText(context, l, pole, label, value, multiline)),
  );

  Future<void> _editText(
    BuildContext context,
    AppLocalizations l,
    StringField pole,
    String label,
    String value,
    bool multiline,
  ) async {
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

  Future<void> _editSlot(
    BuildContext context,
    AppLocalizations l,
    int slot,
    String value,
  ) async {
    final result = await showTextEditDialog(
      context,
      title: '$kSekcjaEkwipunek ${slot + 1}',
      initial: value,
      cancelLabel: l.cancel,
      saveLabel: l.save,
    );
    if (result == null) return;
    await state.setEkwipunekSlot(id, slot, result);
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
      builder: (context) => SizedBox(
        height: 420,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l.historyTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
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
          ],
        ),
      ),
    );
  }

  Future<void> _testWG(
    BuildContext context,
    AppLocalizations l,
    Usluga u,
  ) async {
    final result = await state.testWiarygodnosci(id, u.id);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(kTestWG),
        content: Text(l.testWGResult(result.rzuty.join(', '), result.straty)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _addUsluga(BuildContext context, AppLocalizations l) async {
    final result = await showDialog<(String, int, OkresUslugi)>(
      context: context,
      builder: (context) => _AddUslugaDialog(l: l),
    );
    if (result == null) return;
    await state.addUsluga(id, result.$1, result.$2, result.$3);
  }

  Future<void> _addRomans(BuildContext context, AppLocalizations l) async {
    final result = await showDialog<(String, Uczucie)>(
      context: context,
      builder: (context) => _AddRomansDialog(l: l),
    );
    if (result == null) return;
    await state.addRomans(id, result.$1, result.$2);
  }

  Future<void> _rollUczucie(
    BuildContext context,
    AppLocalizations l,
    Romans r,
  ) async {
    final result = await state.rollUczucie(id, r.id);
    if (!context.mounted) return;
    if (result.efekt == EfektRzutu.jasnoscUmyslu) {
      final oslabienie = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.efektJasnosc),
          content: Text(l.jasnoscBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.jasnoscKeep),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.jasnoscWeaken),
            ),
          ],
        ),
      );
      await state.applyJasnosc(id, r.id, oslabienie: oslabienie ?? false);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_efektTitle(l, result.efekt)),
        content: Text(l.feelingRoll('k${result.kosc}', result.wynik)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.ok),
          ),
        ],
      ),
    );
  }
}

String _efektTitle(AppLocalizations l, EfektRzutu efekt) => switch (efekt) {
  EfektRzutu.poglebienie => l.efektPoglebienie,
  EfektRzutu.frenezja => l.efektFrenezja,
  EfektRzutu.brak || EfektRzutu.jasnoscUmyslu => l.efektBrak,
};

class _AddUslugaDialog extends StatefulWidget {
  const _AddUslugaDialog({required this.l});

  final AppLocalizations l;

  @override
  State<_AddUslugaDialog> createState() => _AddUslugaDialogState();
}

class _AddUslugaDialogState extends State<_AddUslugaDialog> {
  final TextEditingController _nazwa = TextEditingController();
  final TextEditingController _koszt = TextEditingController(text: '1');
  OkresUslugi _okres = OkresUslugi.tydzien;

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return AlertDialog(
      title: Text(l.addUsluga),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nazwa,
            autofocus: true,
            decoration: InputDecoration(labelText: l.uslugaNazwa),
          ),
          TextField(
            controller: _koszt,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.uslugaKoszt),
          ),
          DropdownButtonFormField<OkresUslugi>(
            initialValue: _okres,
            decoration: InputDecoration(labelText: l.uslugaOkres),
            items: <DropdownMenuItem<OkresUslugi>>[
              for (final o in OkresUslugi.values)
                DropdownMenuItem(value: o, child: Text(okresLabel(o))),
            ],
            onChanged: (v) => setState(() => _okres = v ?? _okres),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () {
            final nazwa = _nazwa.text.trim();
            var koszt = int.tryParse(_koszt.text) ?? 1;
            if (koszt < 1) koszt = 1;
            if (koszt > Character.maxWiarygodnosc) {
              koszt = Character.maxWiarygodnosc;
            }
            Navigator.pop(
              context,
              (nazwa.isEmpty ? l.uslugaNazwa : nazwa, koszt, _okres),
            );
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}

class _AddRomansDialog extends StatefulWidget {
  const _AddRomansDialog({required this.l});

  final AppLocalizations l;

  @override
  State<_AddRomansDialog> createState() => _AddRomansDialogState();
}

class _AddRomansDialogState extends State<_AddRomansDialog> {
  final TextEditingController _obiekt = TextEditingController();
  Uczucie _uczucie = Uczucie.zainteresowanie;

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return AlertDialog(
      title: Text(l.addRomans),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _obiekt,
            autofocus: true,
            decoration: InputDecoration(labelText: l.romansObiekt),
          ),
          DropdownButtonFormField<Uczucie>(
            initialValue: _uczucie,
            items: <DropdownMenuItem<Uczucie>>[
              for (final u in Uczucie.values)
                DropdownMenuItem(value: u, child: Text(uczucieLabel(u))),
            ],
            onChanged: (v) => setState(() => _uczucie = v ?? _uczucie),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () {
            final obiekt = _obiekt.text.trim();
            Navigator.pop(
              context,
              (obiekt.isEmpty ? l.romansObiekt : obiekt, _uczucie),
            );
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
