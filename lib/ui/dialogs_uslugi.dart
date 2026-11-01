import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/dialogs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter/material.dart';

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
            Navigator.pop(context, (
              nazwa.isEmpty ? l.uslugaNazwa : nazwa,
              koszt,
              _okres,
            ));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
