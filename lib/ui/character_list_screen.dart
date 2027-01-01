import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
import 'package:epopeja_karta/ui/character_tile.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/services.dart';
import 'package:kuhy_credit/kuhy_credit.dart';
import 'package:material_ui/material_ui.dart';

/// Lists every character and lets the user open, add or delete one.
class CharacterListScreen extends StatelessWidget {
  /// Creates the list screen backed by [state].
  const CharacterListScreen({required this.state, super.key});

  /// Globalny stan aplikacji.
  final AppState state;

  Future<void> _add(BuildContext context, AppLocalizations l) async {
    final name = await showTextEditDialog(
      context,
      l,
      icon: Icons.person_add_alt,
      label: l.addCharacterSemantic,
      initial: '',
    );
    if (name == null) return;
    final c = await state.addCharacter(name);
    if (!context.mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CharacterScreen(state: state, id: c.id),
      ),
    );
  }

  /// A name, or the person glyph for a character without one.
  static Widget _imie(AppLocalizations l, String name) => name.isEmpty
      ? Icon(Icons.person_outline, semanticLabel: l.unnamed)
      : ContentText(name);

  /// The add button and the shared "Created by kuhy" logo under it, both
  /// shrunk when the grid's cell is low.
  Widget _nowa(BuildContext context, AppLocalizations l) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: <Widget>[
        FloatingActionButton(
          onPressed: () => unawaited(_add(context, l)),
          child: Icon(Icons.add, semanticLabel: l.addCharacterSemantic),
        ),
        // The cell is at the top of the screen, so the panel opens downward.
        const KuhyCredit(size: 44, below: true, alignStart: true),
      ],
    ),
  );

  /// Asks once more, by glyph: the name, a cross and a red bin.
  Future<void> _delete(
    BuildContext context,
    AppLocalizations l,
    String id,
    String name,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.delete_forever_outlined,
          semanticLabel: l.deleteCharacterSemantic,
          color: Theme.of(context).colorScheme.error,
        ),
        content: _imie(l, name),
        actions: iconActions(
          context,
          l,
          saveIcon: Icons.delete_forever_outlined,
          saveLabel: l.delete,
          onSave: () => Navigator.pop(context, true),
        ),
      ),
    );
    if (ok ?? false) await state.deleteCharacter(id);
  }

  /// The long-press sheet: what can be done to one character besides
  /// opening it (the tap).
  Future<void> _actions(
    BuildContext context,
    AppLocalizations l,
    String id,
    String name,
  ) async {
    final remove = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: Icon(Icons.delete_outline, semanticLabel: l.delete),
          title: _imie(l, name),
          onTap: () => Navigator.pop(context, true),
        ),
      ),
    );
    if (remove != true || !context.mounted) return;
    await _delete(context, l, id, name);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppPage(
      name: l.appTitle,
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: state,
          builder: (context, _) {
            final records = state.records;
            if (records.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.lg,
                  children: <Widget>[
                    Icon(
                      Icons.group_add_outlined,
                      size: 64,
                      semanticLabel: l.charactersEmptySemantic,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    _nowa(context, l),
                  ],
                ),
              );
            }
            // Tiles in a paged grid, so the screen never scrolls vertically no
            // matter how many characters there are; the per-character delete
            // action sits behind a long-press instead of on every row.
            return FitGrid(
              columns: 2,
              minSquare: 0.65,
              itemCount: records.length + 1,
              itemBuilder: (context, i) {
                // First, so that adding never takes a swipe.
                if (i == 0) return Center(child: _nowa(context, l));
                final c = records[i - 1].current;
                // A long press deletes; the keyboard does it by Delete or
                // the menu key (WCAG 2.1.1).
                void actions() => unawaited(_actions(context, l, c.id, c.name));
                final tile = CharacterTile(
                  name: _imie(l, c.name),
                  stats: <(IconData, String, int)>[
                    for (final (f, v) in <(IntField, int)>[
                      (IntField.cialo, c.cialo),
                      (IntField.rozum, c.rozum),
                      (IntField.wola, c.wola),
                      (IntField.pp, c.pp),
                    ])
                      (intFieldGlyph(f), intFieldLabel(l, f), v),
                  ],
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CharacterScreen(state: state, id: c.id),
                    ),
                  ),
                  onLongPress: actions,
                );
                return CallbackShortcuts(
                  bindings: <ShortcutActivator, VoidCallback>{
                    const SingleActivator(LogicalKeyboardKey.delete): actions,
                    const SingleActivator(LogicalKeyboardKey.contextMenu):
                        actions,
                  },
                  child: tile,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
