/// One glyph per rules concept, reused on every screen, so the sheet can be
/// read without words. The old names live on as spoken labels
/// (`labels.dart`), never painted.
library;

import 'package:epopeja_karta/models/character.dart';
import 'package:material_ui/material_ui.dart';

/// Glyph of a numeric field.
IconData intFieldGlyph(IntField pole) => switch (pole) {
  IntField.cialo => Icons.fitness_center,
  IntField.rozum => Icons.psychology_outlined,
  IntField.wola => Icons.local_fire_department_outlined,
  IntField.fama => Icons.campaign_outlined,
  IntField.ochr => Icons.shield,
  IntField.ochrMax => Icons.shield_outlined,
  IntField.wiarygodnosc => Icons.handshake_outlined,
  IntField.pp => Icons.favorite,
  IntField.poziom => Icons.military_tech_outlined,
};

/// Glyph of a text field.
IconData stringFieldGlyph(StringField pole) => switch (pole) {
  StringField.name => Icons.badge_outlined,
  StringField.pochodzenie => Icons.cottage_outlined,
  StringField.postawa => Icons.theater_comedy_outlined,
  StringField.ekwipunekNotes => Icons.backpack_outlined,
  StringField.notatki => Icons.notes,
};

/// Glyph of a Stan.
IconData stanGlyph(Stan stan) => switch (stan) {
  Stan.zmeczenie => Icons.battery_1_bar,
  Stan.rozkojarzenie => Icons.blur_on,
  Stan.poruszenie => Icons.waves,
};

/// Glyph of a service period.
IconData okresGlyph(OkresUslugi okres) => switch (okres) {
  OkresUslugi.wachta => Icons.schedule,
  OkresUslugi.dzien => Icons.wb_sunny_outlined,
  OkresUslugi.tydzien => Icons.date_range,
  OkresUslugi.stala => Icons.all_inclusive,
};

/// Usługi section.
const IconData kUslugiGlyph = Icons.room_service_outlined;

/// Romanse section.
const IconData kRomanseGlyph = Icons.local_florist_outlined;

/// Any die roll.
const IconData kRollGlyph = Icons.casino_outlined;

/// Firearm marker on a weapon slot.
const IconData kPalnaGlyph = Icons.gps_fixed;

/// Armour value on an equipment slot.
const IconData kPancerzGlyph = Icons.security;

/// Wzajemność: the feeling is returned.
const IconData kWzajemnoscGlyph = Icons.sync_alt;

/// Jasność Umysłu.
const IconData kJasnoscGlyph = Icons.lightbulb_outline;

/// A row of [max] hearts with [filled] of them filled: the level of a
/// feeling, counted instead of named.
class HeartPips extends StatelessWidget {
  /// Shows [filled] of [max] hearts.
  const HeartPips({
    required this.filled,
    required this.max,
    required this.semanticLabel,
    super.key,
  });

  /// Filled hearts.
  final int filled;

  /// All hearts.
  final int max;

  /// Spoken name of the level.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < max; i++)
              Icon(
                i < filled ? Icons.favorite : Icons.favorite_border,
                size: 16,
                color: color,
              ),
          ],
        ),
      ),
    );
  }
}

/// A glyph followed by a number or short value, e.g. shield + `3/5`.
class GlyphValue extends StatelessWidget {
  /// Shows [icon] (spoken as [semanticLabel]) next to [value].
  const GlyphValue({
    required this.icon,
    required this.value,
    required this.semanticLabel,
    super.key,
    this.style,
  });

  /// The concept.
  final IconData icon;

  /// Its value: digits, die notation or a dash.
  final String value;

  /// Spoken name of the concept.
  final String semanticLabel;

  /// Style of [value].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(
        icon,
        size: 16,
        semanticLabel: semanticLabel,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 3),
      Text(value, style: style),
    ],
  );
}
