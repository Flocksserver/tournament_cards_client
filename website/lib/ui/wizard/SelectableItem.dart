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
    return Padding(
      padding: EdgeInsets.fromLTRB(0.0, 0.0, 8.0, 0.0),
      child: Material(
        color: selected ? c.accentSoft : c.surface,
        borderRadius: shape,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          child: Container(
            height: 120.0,
            width: 150.0,
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(width: 2.0, color: selected ? c.accent : c.line),
              borderRadius: shape,
            ),
            child: Center(
              child: Text(
                buttonText,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? c.accent : c.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
