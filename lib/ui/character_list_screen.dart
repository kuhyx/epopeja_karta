import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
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
          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, i) {
              final c = records[i].current;
              final name = c.name.isEmpty ? l.unnamed : c.name;
              return ListTile(
                title: Text(name),
                subtitle: Text(
                  'C ${c.cialo} · R ${c.rozum} · W ${c.wola} · PP ${c.pp}',
                ),
                onTap: () => unawaited(
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CharacterScreen(state: state, id: c.id),
                    ),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => unawaited(_delete(context, l, c.id, name)),
                ),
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
