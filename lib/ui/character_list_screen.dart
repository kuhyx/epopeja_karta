import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
import 'package:epopeja_karta/ui/character_tile.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/material.dart';

/// Lists every character and lets the user open, add or delete one.
class CharacterListScreen extends StatelessWidget {
  /// Creates the list screen backed by [state].
  const CharacterListScreen({required this.state, super.key});

  /// Globalny stan aplikacji.
  final AppState state;

  Future<void> _add(BuildContext context, AppLocalizations l) async {
    final name = await showTextEditDialog(
      context,
      title: l.addCharacter,
      initial: '',
      cancelLabel: l.cancel,
      saveLabel: l.save,
    );
    if (name == null) return;
    final c = await state.addCharacter(name.isEmpty ? l.unnamed : name);
    if (!context.mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CharacterScreen(state: state, id: c.id),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    AppLocalizations l,
    String id,
    String name,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteCharacterTitle),
        content: Text(l.deleteCharacterBody(name)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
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
          leading: const Icon(Icons.delete_outline),
          title: Text(l.delete),
          subtitle: Text(name),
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
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final records = state.records;
          if (records.isEmpty) {
            return Center(child: Text(l.charactersEmpty));
          }
          // Tiles in a paged grid, so the screen never scrolls vertically no
          // matter how many characters there are; the per-character delete
          // action sits behind a long-press instead of on every row.
          return FitGrid(
            columns: 2,
            minSquare: 0.6,
            itemCount: records.length,
            itemBuilder: (context, i) {
              final c = records[i].current;
              final name = c.name.isEmpty ? l.unnamed : c.name;
              return CharacterTile(
                name: name,
                stats: 'C ${c.cialo} · R ${c.rozum} · W ${c.wola} · PP ${c.pp}',
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CharacterScreen(state: state, id: c.id),
                  ),
                ),
                onLongPress: () => unawaited(_actions(context, l, c.id, name)),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => unawaited(_add(context, l)),
        tooltip: l.addCharacter,
        child: const Icon(Icons.add),
      ),
    );
  }
}
