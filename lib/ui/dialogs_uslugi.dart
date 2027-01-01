import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/icon_dialog.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:material_ui/material_ui.dart';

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
          icon: kUslugiGlyph,
          label: l.sekcjaUslugi,
          child: ListView(
            children: <Widget>[
              ListTile(
                title: GlyphValue(
                  icon: intFieldGlyph(IntField.wiarygodnosc),
                  semanticLabel: l.occupiedPoints('${c.zajetaWiarygodnosc}'),
                  value: '${c.zajetaWiarygodnosc}/${Character.maxWiarygodnosc}',
                ),
              ),
              for (final u in c.uslugi)
                ListTile(
                  title: ContentText(u.nazwa.isEmpty ? kPusto : u.nazwa),
                  subtitle: Row(
                    children: <Widget>[
                      GlyphValue(
                        icon: intFieldGlyph(IntField.wiarygodnosc),
                        semanticLabel: l.uslugaKoszt,
                        value: '${u.koszt}',
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        okresGlyph(u.okres),
                        size: 16,
                        semanticLabel: okresLabel(l, u.okres),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (u.okres != OkresUslugi.stala)
                        IconButton(
                          tooltip: l.tooltip_roll,
                          icon: Icon(
                            kRollGlyph,
                            semanticLabel: l.testWGSemantic,
                          ),
                          onPressed: () => unawaited(_testWG(context, l, u)),
                        ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          semanticLabel: l.delete,
                        ),
                        onPressed: () =>
                            unawaited(state.removeUsluga(id, u.id)),
                      ),
                    ],
                  ),
                ),
              ListTile(
                leading: Icon(Icons.add, semanticLabel: l.addUslugaSemantic),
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
      icon: kRollGlyph,
      label: l.testWGSemantic,
      content: Builder(
        // The dialog's own theme, which can change while it is open.
        builder: (context) {
          final theme = Theme.of(context);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                result.rzuty.join('  '),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              GlyphValue(
                icon: intFieldGlyph(IntField.wiarygodnosc),
                semanticLabel: l.poleWiarygodnosc,
                value: '−${result.straty}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: result.straty > 0 ? theme.colorScheme.error : null,
                ),
              ),
            ],
          );
        },
      ),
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
      icon: dialogGlyph(context, kUslugiGlyph, l.addUslugaSemantic),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nazwa,
            autofocus: true,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.label_outline,
                semanticLabel: l.uslugaNazwa,
              ),
            ),
          ),
          TextField(
            controller: _koszt,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: Icon(
                intFieldGlyph(IntField.wiarygodnosc),
                semanticLabel: l.uslugaKoszt,
              ),
            ),
          ),
          AppMenuField<OkresUslugi>(
            tooltip: l.uslugaOkres,
            icon: const Icon(Icons.event_repeat),
            initialValue: _okres,
            items: <DropdownMenuItem<OkresUslugi>>[
              for (final o in OkresUslugi.values)
                DropdownMenuItem(
                  value: o,
                  child: Icon(okresGlyph(o), semanticLabel: okresLabel(l, o)),
                ),
            ],
            onChanged: (v) => setState(() => _okres = v ?? _okres),
          ),
        ],
      ),
      actions: iconActions(
        context,
        l,
        onSave: () {
          var koszt = int.tryParse(_koszt.text) ?? 1;
          if (koszt < 1) koszt = 1;
          if (koszt > Character.maxWiarygodnosc) {
            koszt = Character.maxWiarygodnosc;
          }
          Navigator.pop(context, (_nazwa.text.trim(), koszt, _okres));
        },
      ),
    );
  }
}
