import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/material.dart';

/// Shows a plain informational dialog with a single OK button.
Future<void> showInfoDialog(
  BuildContext context,
  AppLocalizations l, {
  required String title,
  required String body,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: Text(body),
    actions: <Widget>[
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(l.ok),
      ),
    ],
  ),
);

/// A full-height sheet used by the sections that would otherwise make the
/// character sheet scroll.
class SectionSheet extends StatelessWidget {
  /// Creates a sheet titled [title] wrapping [child].
  const SectionSheet({required this.title, required this.child, super.key});

  /// Nagłówek sekcji.
  final String title;

  /// Zawartość sekcji.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.75,
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

/// Picks a Pochodzenie from the starter table, or falls back to free text.
///
/// Returns `(id, text)`: a non-null id means a table entry, a null id with
/// text means a custom origin, and `null` means the player cancelled.
Future<(PochodzenieId?, String)?> showPochodzeniePicker(
  BuildContext context,
  AppLocalizations l,
  Character c,
) => showModalBottomSheet<(PochodzenieId?, String)>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SectionSheet(
    title: l.pochodzenie,
    child: ListView(
      children: <Widget>[
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l.wlasne),
          onTap: () => unawaited(_pickCustom(context, l, c.pochodzenie)),
        ),
        const Divider(height: 1),
        for (final w in kPochodzenia)
          ListTile(
            selected: c.pochodzenieId == w.id,
            title: Text(pochodzenieNazwa(l, w.id)),
            subtitle: Text(
              '${l.wgOchr('${w.wg}', '${w.ochr}')}'
              '${w.startowePP == null ? '' : ' · '
                        '${l.startowePP('${w.startowePP}')}'}'
              '${w.wg == c.wiarygodnosc && w.ochr == c.ochrMax ? ' · '
                        '${l.pasujeDoPostaci}' : ''}'
              '\n${pochodzenieOpis(l, w.id)}',
            ),
            isThreeLine: true,
            onTap: () => Navigator.pop(context, (w.id, c.pochodzenie)),
          ),
      ],
    ),
  ),
);

Future<void> _pickCustom(
  BuildContext context,
  AppLocalizations l,
  String initial,
) async {
  final text = await showTextEditDialog(
    context,
    title: l.wlasneWpisz,
    initial: initial,
    cancelLabel: l.cancel,
    saveLabel: l.save,
  );
  if (text == null || !context.mounted) return;
  Navigator.pop(context, (null, text));
}

/// Picks a Postawa from the k12 table, or falls back to free text.
Future<(PostawaId?, String)?> showPostawaPicker(
  BuildContext context,
  AppLocalizations l,
  Character c,
) => showModalBottomSheet<(PostawaId?, String)>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SectionSheet(
    title: l.postawa,
    child: ListView(
      children: <Widget>[
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l.wlasne),
          onTap: () => unawaited(_pickCustom(context, l, c.postawa)),
        ),
        const Divider(height: 1),
        for (var i = 0; i < kPostawy.length; i++)
          ListTile(
            selected: c.postawaId == kPostawy[i],
            leading: Text(l.kostka('${i + 1}')),
            title: Text(postawaNazwa(l, kPostawy[i])),
            subtitle: Text(postawaPytanie(l, kPostawy[i])),
            onTap: () => Navigator.pop(context, (kPostawy[i], c.postawa)),
          ),
      ],
    ),
  ),
);

/// Edits one equipment slot: its name and, per the starter, the damage die
/// it deals when the item is a weapon.
class EkwipunekSlotDialog extends StatefulWidget {
  /// Creates the editor for [slot] (0-based) holding [wartosc].
  const EkwipunekSlotDialog({
    required this.l,
    required this.slot,
    required this.wartosc,
    super.key,
  });

  /// Tłumaczenia.
  final AppLocalizations l;

  /// Numer slotu liczony od zera.
  final int slot;

  /// Aktualna zawartość slotu.
  final EkwipunekSlot wartosc;

  @override
  State<EkwipunekSlotDialog> createState() => _EkwipunekSlotDialogState();
}

class _EkwipunekSlotDialogState extends State<EkwipunekSlotDialog> {
  late final TextEditingController _nazwa = TextEditingController(
    text: widget.wartosc.nazwa,
  );
  late KoscBroni? _kosc = widget.wartosc.kosc;
  late bool _palna = widget.wartosc.palna;

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return AlertDialog(
      title: Text(l.slotTytul('${widget.slot + 1}')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nazwa,
            autofocus: true,
            decoration: InputDecoration(labelText: l.uslugaNazwa),
          ),
          DropdownButtonFormField<KoscBroni?>(
            initialValue: _kosc,
            decoration: InputDecoration(labelText: l.koscObrazen),
            items: <DropdownMenuItem<KoscBroni?>>[
              DropdownMenuItem<KoscBroni?>(child: Text(l.nieBron)),
              for (final k in KoscBroni.values)
                DropdownMenuItem<KoscBroni?>(
                  value: k,
                  child: Text(koscLabel(l, k.scianki)),
                ),
            ],
            onChanged: (v) => setState(() => _kosc = v),
          ),
          if (_kosc != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.bronPalna),
              value: _palna,
              onChanged: (v) => setState(() => _palna = v),
            ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            (_nazwa.text.trim(), _kosc, _kosc != null && _palna),
          ),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// The Usługi section: the list, the Test Wiarygodności roll and adding.
class UslugiSheet extends StatelessWidget {
  /// Creates the sheet for character [id] backed by [state].
  const UslugiSheet({required this.state, required this.id, super.key});

  /// Globalny stan aplikacji.
  final AppState state;

  /// Identyfikator postaci.
  final String id;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final c = state.characterOf(id);
        return SectionSheet(
          title: l.sekcjaUslugi,
          child: ListView(
            children: <Widget>[
              ListTile(
                title: Text(l.occupiedPoints('${c.zajetaWiarygodnosc}')),
              ),
              for (final u in c.uslugi)
                ListTile(
                  title: Text(u.nazwa),
                  subtitle: Text(
                    l.uslugaOpis(
                      '${u.koszt}',
                      l.skrotWiarygodnosc,
                      okresLabel(l, u.okres),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (u.okres != OkresUslugi.stala)
                        IconButton(
                          icon: const Icon(Icons.casino_outlined),
                          tooltip: l.testWG,
                          onPressed: () => unawaited(_testWG(context, l, u)),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            unawaited(state.removeUsluga(id, u.id)),
                      ),
                    ],
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(l.addUsluga),
                onTap: () => unawaited(_add(context, l)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _testWG(
    BuildContext context,
    AppLocalizations l,
    Usluga u,
  ) async {
    final result = await state.testWiarygodnosci(id, u.id);
    if (!context.mounted) return;
    await showInfoDialog(
      context,
      l,
      title: l.testWG,
      body: l.testWGResult(result.rzuty.join(', '), '${result.straty}'),
    );
  }

  Future<void> _add(BuildContext context, AppLocalizations l) async {
    final result = await showDialog<(String, int, OkresUslugi)>(
      context: context,
      builder: (context) => _AddUslugaDialog(l: l),
    );
    if (result == null) return;
    await state.addUsluga(id, result.$1, result.$2, result.$3);
  }
}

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
                DropdownMenuItem(value: o, child: Text(okresLabel(l, o))),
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

/// The Romanse section: feelings, the feeling die and Jasność Umysłu.
class RomanseSheet extends StatelessWidget {
  /// Creates the sheet for character [id] backed by [state].
  const RomanseSheet({required this.state, required this.id, super.key});

  /// Globalny stan aplikacji.
  final AppState state;

  /// Identyfikator postaci.
  final String id;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final c = state.characterOf(id);
        return SectionSheet(
          title: l.sekcjaRomanse,
          child: ListView(
            children: <Widget>[
              for (final r in c.romanse)
                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        title: Text(r.obiekt),
                        subtitle: Text(
                          '${uczucieLabel(l, r.uczucieBG)} · '
                          '${uczucieObiektuLabel(l, r.uczucieObiektu)}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              unawaited(state.removeRomans(id, r.id)),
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
                            onPressed: () => unawaited(_roll(context, l, r.id)),
                          ),
                          if (r.wzajemnosc)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Chip(label: Text(l.wzajemnosc)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(l.addRomans),
                onTap: () => unawaited(_add(context, l)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _add(BuildContext context, AppLocalizations l) async {
    final result = await showDialog<(String, Uczucie)>(
      context: context,
      builder: (context) => _AddRomansDialog(l: l),
    );
    if (result == null) return;
    await state.addRomans(id, result.$1, result.$2);
  }

  Future<void> _roll(
    BuildContext context,
    AppLocalizations l,
    String romansId,
  ) async {
    final result = await state.rollUczucie(id, romansId);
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
      await state.applyJasnosc(
        id,
        romansId,
        oslabienie: oslabienie ?? false,
      );
      return;
    }
    await showInfoDialog(
      context,
      l,
      title: efektTitle(l, result.efekt),
      body: l.feelingRoll(koscLabel(l, result.kosc), '${result.wynik}'),
    );
  }
}

/// Title shown for the outcome of a feeling roll.
String efektTitle(AppLocalizations l, EfektRzutu efekt) => switch (efekt) {
  EfektRzutu.poglebienie => l.efektPoglebienie,
  EfektRzutu.frenezja => l.efektFrenezja,
  EfektRzutu.brak || EfektRzutu.jasnoscUmyslu => l.efektBrak,
};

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
                DropdownMenuItem(value: u, child: Text(uczucieLabel(l, u))),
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
