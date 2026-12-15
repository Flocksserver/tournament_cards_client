import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppConstants.dart';

/// A tile to choose one of several variants.
class SelectableItem extends StatelessWidget {
  final String buttonText;
  final bool selected;
  final VoidCallback onTap;

  SelectableItem({required this.buttonText, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0.0, 0.0, 8.0, 0.0),
      child: InkWell(
        splashColor: AppConstants.mainColor,
        onTap: onTap,
        child: Container(
          height: 150.0,
          width: 150.0,
          child: Center(
            child: Text(buttonText, textAlign: TextAlign.center),
          ),
          decoration: BoxDecoration(
            border: Border.all(width: 2.0, color: selected ? AppConstants.mainColor : AppConstants.greyColor),
            borderRadius: BorderRadius.all(Radius.circular(5.0)),
          ),
        ),
      ),
    );
  }
}
