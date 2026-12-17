import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/ui/TTTheme.dart';

/// A tile to choose one of several variants (like the chips of the design system, as a large tile).
class SelectableItem extends StatelessWidget {
  final String buttonText;
  final bool selected;
  final VoidCallback onTap;

  SelectableItem({required this.buttonText, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = TTColors.of(context);
    final shape = BorderRadius.circular(TTTheme.radius);
    final style = TextStyle(fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? c.accent : c.ink);
    // the tile grows with its label; its width is that of the bold (selected) label, so choosing
    // a variant never re-wraps or resizes it
    final label = Stack(
      alignment: Alignment.center,
      children: [
        Visibility.maintain(
          visible: false,
          child: Text(
            buttonText,
            textAlign: TextAlign.center,
            style: style.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(buttonText, textAlign: TextAlign.center, style: style),
      ],
    );
    return Material(
      color: selected ? c.accentSoft : c.surface,
      borderRadius: shape,
      child: InkWell(
        borderRadius: shape,
        onTap: onTap,
        child: Container(
          height: 120.0,
          constraints: BoxConstraints(minWidth: 150.0),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(width: 2.0, color: selected ? c.accent : c.line),
            borderRadius: shape,
          ),
          child: Center(widthFactor: 1.0, child: label),
        ),
      ),
    );
  }
}
