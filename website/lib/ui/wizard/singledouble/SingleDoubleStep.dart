import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/ui/wizard/SelectableItem.dart';

class SingleDoubleStep {
  Step build(BuildContext context, int stepNumber, int currentStep, PDFGeneration pdfGeneration) {
    return Step(
      title: Text(AppLocalizations.of(context).titleStep0),
      content: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 200),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 32.0),
              child: Align(alignment: Alignment.center, child: Text(AppLocalizations.of(context).step0Description)),
            ),
            StatefulBuilder(
              builder: (context, setState) => Wrap(
                alignment: WrapAlignment.center,
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  for (final entry in {
                    TournamentType.SINGLE: AppLocalizations.of(context).single,
                    TournamentType.DOUBLE: AppLocalizations.of(context).double,
                  }.entries)
                    SelectableItem(
                      buttonText: entry.value,
                      selected: pdfGeneration.type == entry.key,
                      onTap: () => setState(() => pdfGeneration.type = entry.key),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      isActive: currentStep >= stepNumber,
      state: currentStep == stepNumber ? StepState.editing : (currentStep > stepNumber ? StepState.complete : StepState.disabled),
    );
  }
}
