import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/ui/wizard/OptionGroup.dart';

class TablesStep {
  Step build(BuildContext context, int stepNumber, int currentStep, PDFGeneration pdfGeneration, TextEditingController numberOfTablesController) {
    return Step(
      title: Text(AppLocalizations.of(context).titleStep3),
      content: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 16.0),
              child: Align(
                alignment: Alignment.center,
                child: Text(AppLocalizations.of(context).step3Description),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 0.0),
                child: TextField(
                  controller: numberOfTablesController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context).numberOfTables),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ),
            // only if a round needs several sub-rounds
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: numberOfTablesController,
              builder: (context, value, _) {
                final tables = int.tryParse(value.text) ?? 0;
                final fillUp = pdfGeneration.matchesPerSubRound(tables, DistributeOptions.fillUp);
                final evenly = pdfGeneration.matchesPerSubRound(tables, DistributeOptions.evenly);
                if (fillUp.length < 2) {
                  return SizedBox.shrink();
                }
                final texts = AppLocalizations.of(context);
                return OptionGroup(
                  key: ValueKey('distribute_option_$tables'),
                  question: texts.distributeQuestion(pdfGeneration.matchesPerRound, tables, fillUp.length),
                  initialValue: pdfGeneration.distributeOption,
                  onChanged: (v) => pdfGeneration.distributeOption = v,
                  options: [
                    OptionEntry(value: DistributeOptions.fillUp, title: texts.distributeFillUp, subtitle: texts.matchesPerSubRound(fillUp)),
                    OptionEntry(value: DistributeOptions.evenly, title: texts.distributeEvenly, subtitle: texts.matchesPerSubRound(evenly)),
                  ],
                );
              },
            ),
          ],
        ),
      isActive: currentStep >= stepNumber,
      state: currentStep == stepNumber ? StepState.editing : (currentStep > stepNumber ? StepState.complete : StepState.disabled),
    );
  }
}
