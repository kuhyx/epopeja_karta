import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/icon_dialog.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:material_ui/material_ui.dart';

/// The BG's feeling: hearts counting its level (1–4) and its die.
Widget uczucieBadge(AppLocalizations l, Uczucie u) => Row(
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    HeartPips(
      filled: u.index + 1,
      max: Uczucie.values.length,
      semanticLabel: uczucieLabel(l, u),
    ),
    const SizedBox(width: 6),
    Text(koscLabel(l, u.kosc)),
  ],
);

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
          icon: kRomanseGlyph,
          label: l.sekcjaRomanse,
          child: ListView(
            children: <Widget>[
              for (final r in c.romanse) _card(context, l, r),
              ListTile(
                leading: Icon(Icons.add, semanticLabel: l.addRomansSemantic),
                onTap: () => unawaited(_add(context, l)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, AppLocalizations l, Romans r) => AppCard(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        ListTile(
          title: ContentText(r.obiekt.isEmpty ? kPusto : r.obiekt),
          subtitle: Align(
            alignment: Alignment.centerLeft,
            child: uczucieBadge(l, r.uczucieBG),
          ),
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, semanticLabel: l.delete),
            onPressed: () => unawaited(state.removeRomans(id, r.id)),
          ),
        ),
        Row(
          children: <Widget>[
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.remove, semanticLabel: l.romansObiekt),
              onPressed: () =>
                  unawaited(state.adjustUczucieObiektu(id, r.id, -1)),
            ),
            HeartPips(
              filled: r.uczucieObiektu.index,
              max: UczucieObiektu.values.length - 1,
              semanticLabel: uczucieObiektuLabel(l, r.uczucieObiektu),
            ),
            IconButton(
              icon: Icon(Icons.add, semanticLabel: l.romansObiekt),
              onPressed: () =>
                  unawaited(state.adjustUczucieObiektu(id, r.id, 1)),
            ),
            IconButton(
              tooltip: l.tooltip_roll,
              icon: Icon(kRollGlyph, semanticLabel: l.rollFeelingSemantic),
              onPressed: () => unawaited(_roll(context, l, r.id)),
            ),
            if (r.wzajemnosc)
              Icon(
                kWzajemnoscGlyph,
                semanticLabel: l.wzajemnosc,
                color: Theme.of(context).colorScheme.primary,
              ),
          ],
        ),
      ],
    ),
  );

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
        builder: (context) => _JasnoscDialog(l: l),
      );
      await state.applyJasnosc(id, romansId, oslabienie: oslabienie ?? false);
      return;
    }
    final efekt = efektGlyph(l, result.efekt);
    await showInfoDialog(
      context,
      l,
      icon: efekt.icon,
      label: efekt.label,
      iconColor: result.efekt == EfektRzutu.frenezja
          ? Theme.of(context).colorScheme.error
          : null,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(koscLabel(l, result.kosc)),
          bigNumber(context, '${result.wynik}'),
        ],
      ),
    );
  }
}

/// Jasność Umysłu: keep the feeling (heart) or weaken it for +1 PP
/// (broken heart, `+1` beside the PP glyph).
class _JasnoscDialog extends StatelessWidget {
  const _JasnoscDialog({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: dialogGlyph(context, kJasnoscGlyph, l.efektJasnoscSemantic),
    actionsAlignment: MainAxisAlignment.spaceEvenly,
    actions: <Widget>[
      IconButton(
        tooltip: l.tooltip_keep,
        onPressed: () => Navigator.pop(context, false),
        icon: Icon(Icons.favorite, semanticLabel: l.jasnoscKeep),
      ),
      Tooltip(
        message: l.tooltip_weaken,
        child: FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: Icon(
            Icons.heart_broken_outlined,
            semanticLabel: l.jasnoscWeakenSemantic,
          ),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('+1 '),
              Icon(intFieldGlyph(IntField.pp), size: 16),
            ],
          ),
        ),
      ),
    ],
  );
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
      icon: dialogGlyph(context, kRomanseGlyph, l.addRomansSemantic),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _obiekt,
            autofocus: true,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.person_outline,
                semanticLabel: l.romansObiekt,
              ),
            ),
          ),
          AppMenuField<Uczucie>(
            tooltip: l.uczucie,
            initialValue: _uczucie,
            items: <DropdownMenuItem<Uczucie>>[
              for (final u in Uczucie.values)
                DropdownMenuItem(value: u, child: uczucieBadge(l, u)),
            ],
            onChanged: (v) => setState(() => _uczucie = v ?? _uczucie),
          ),
        ],
      ),
      actions: iconActions(
        context,
        l,
        onSave: () => Navigator.pop(context, (_obiekt.text.trim(), _uczucie)),
      ),
    );
  }
}
