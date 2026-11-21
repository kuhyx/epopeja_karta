import 'package:material_ui/material_ui.dart';

/// Text the app only displays: names the player typed and rulebook
/// entries. Everything the app itself says is a glyph or a number; this
/// widget marks the exceptions, so the no-words guard test can tell them
/// apart from chrome.
class ContentText extends StatelessWidget {
  /// Shows [data] like a [Text] with the same arguments.
  const ContentText(
    this.data, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  /// The content itself.
  final String data;

  /// See [Text.style].
  final TextStyle? style;

  /// See [Text.maxLines].
  final int? maxLines;

  /// See [Text.overflow].
  final TextOverflow? overflow;

  /// See [Text.textAlign].
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    data,
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    textAlign: textAlign,
  );
}
