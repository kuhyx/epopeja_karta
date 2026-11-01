import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/dialogs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter/material.dart';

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
      await state.applyJasnosc(id, romansId, oslabienie: oslabienie ?? false);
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
            Navigator.pop(context, (
              obiekt.isEmpty ? l.romansObiekt : obiekt,
              _uczucie,
            ));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
