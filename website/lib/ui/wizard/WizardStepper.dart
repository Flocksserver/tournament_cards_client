import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/logic/GeneratorBLoC.dart';
import 'package:tournament_cards_website/domain/logic/WizardBLoC.dart';
import 'package:tournament_cards_website/domain/model/AbsoluteNavigationRequest.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/RelativeNavigationRequest.dart';

class WizardStepper extends StatelessWidget {
  final List<Step> steps;
  final int currentStep;
  final WizardBLoC wizardBLoC;
  final GeneratorBLoC generatorBLoC;
  final PDFGeneration pdfModel;

  WizardStepper({required this.steps, required this.currentStep, required this.wizardBLoC, required this.generatorBLoC, required this.pdfModel});

  @override
  Widget build(BuildContext context) {
    return Stepper(
      type: StepperType.vertical,
      physics: ScrollPhysics(),
      currentStep: currentStep,
      controlsBuilder: (BuildContext context, ControlsDetails details) {
        return Container(
          margin: EdgeInsets.only(top: 16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints.tightFor(height: 44.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Container(
                  margin: EdgeInsetsDirectional.only(start: 8.0),
                  child: currentStep == 0 ? Container() : TextButton(
                    onPressed: () => wizardBLoC.relativeNavigationSink.add(RelativeNavigationRequest(wizardNav: WizardNav.BACK, numberOfSteps: steps.length - 1, pdfGeneration: pdfModel)),
                    style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant),
                    child: Text(AppLocalizations.of(context).buttonBack),
                  ),
                ),
                SizedBox(width: 16),
                FilledButton(
                  onPressed: () =>  currentStep == steps.length - 1 ?
                  generatorBLoC.generatePDFSink.add(pdfModel)
                      : wizardBLoC.relativeNavigationSink.add(RelativeNavigationRequest(wizardNav: WizardNav.NEXT, numberOfSteps: steps.length - 1, pdfGeneration: pdfModel)),
                  child: currentStep == steps.length - 1 ? Text(AppLocalizations.of(context).buttonGen) : Text(AppLocalizations.of(context).buttonNext),
                ),
              ],
            ),
          ),
        );
      },
      onStepTapped: (step) => wizardBLoC.absoluteNavigationSink.add(AbsoluteNavigationRequest(stepNumber: step, pdfGeneration: pdfModel)),
      steps: steps,
    );
  }
}
