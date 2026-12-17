import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/ui/wizard/SelectableItem.dart';
import 'package:tournament_cards_website/ui/wizard/export/PlanPreview.dart';

class ExportStep {
  Step build(BuildContext context, int stepNumber, int currentStep, PDFGeneration pdfGeneration) {
    return Step(
      title: Text(AppLocalizations.of(context).titleStep4),
      content: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 200),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 32.0),
              child: Align(alignment: Alignment.center, child: Text(AppLocalizations.of(context).step4Description)),
            ),
            StatefulBuilder(
              builder: (context, setState) => Wrap(
                alignment: WrapAlignment.center,
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  for (final entry in {
                    SheetType.ROUTE_CARD: AppLocalizations.of(context).routeCard,
                    SheetType.REFEREE_SHEET: AppLocalizations.of(context).refereeSheet,
                  }.entries)
                    SelectableItem(
                      buttonText: entry.value,
                      selected: pdfGeneration.sheetType == entry.key,
                      onTap: () => setState(() => pdfGeneration.sheetType = entry.key),
                    ),
                ],
              ),
            ),
            // the Stepper builds the content of all steps, the plan is only drawn in this one
            if (currentStep == stepNumber) PlanPreview(key: PlanPreview.keyFor(pdfGeneration), request: pdfGeneration),
          ],
        ),
      ),
      isActive: currentStep >= stepNumber,
      state: currentStep == stepNumber ? StepState.editing : (currentStep > stepNumber ? StepState.complete : StepState.disabled),
    );
  }
}
