import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppConstants.dart';

class OptionEntry {
  final int value;
  final String title;
  final String subtitle;

  OptionEntry({required this.value, required this.title, required this.subtitle});
}

/// A question with radio buttons, keeps its own selection.
class OptionGroup extends StatefulWidget {
  final String question;
  final List<OptionEntry> options;
  final int initialValue;
  final ValueChanged<int> onChanged;

  OptionGroup({Key? key, required this.question, required this.options, required this.initialValue, required this.onChanged}) : super(key: key);

  @override
  _OptionGroupState createState() => _OptionGroupState();
}

class _OptionGroupState extends State<OptionGroup> {
  late int _value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 500),
      child: Padding(
        padding: EdgeInsets.only(top: 24.0),
        child: RadioGroup<int>(
          groupValue: _value,
          onChanged: (v) {
            if (v == null) return;
            setState(() => _value = v);
            widget.onChanged(v);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.question),
              ...widget.options.map((o) => RadioListTile<int>(
                    value: o.value,
                    activeColor: AppConstants.mainColor,
                    contentPadding: EdgeInsets.zero,
                    title: Text(o.title),
                    subtitle: Text(o.subtitle),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
