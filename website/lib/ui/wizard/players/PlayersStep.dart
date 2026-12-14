import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/ui/wizard/OptionGroup.dart';

class PlayersStep {
  Step build(BuildContext context, int stepNumber, int currentStep, PDFGeneration pdfGeneration, TextEditingController numberOfPlayersController) {
    return Step(
      title: Text(AppLocalizations.of(context).titleStep1),
      content: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 16.0),
              child: Align(
                alignment: Alignment.center,
                child: Text(AppLocalizations.of(context).step1Description),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 0.0),
                child: TextField(
                  controller: numberOfPlayersController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context).numberOfPlayers),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ),
            // only for doubles if not all players fit into doubles
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: numberOfPlayersController,
              builder: (context, value, _) {
                final players = int.tryParse(value.text) ?? 0;
                final remaining = players % 4;
                if (pdfGeneration.type != TournamentType.DOUBLE || players < 4 || remaining == 0) {
                  return SizedBox.shrink();
                }
                final texts = AppLocalizations.of(context);
                return OptionGroup(
                  key: ValueKey('draw_option_$players'),
                  question: texts.drawOptionQuestion(players),
                  initialValue: pdfGeneration.drawOption == DrawOptions.forceDoubleOnly ? DrawOptions.forceDoubleOnly : DrawOptions.allInAction,
                  onChanged: (v) => pdfGeneration.drawOption = v,
                  options: [
                    OptionEntry(value: DrawOptions.allInAction, title: texts.drawOptionAllIn, subtitle: texts.drawOptionAllInDetail(remaining)),
                    OptionEntry(value: DrawOptions.forceDoubleOnly, title: texts.drawOptionByes, subtitle: texts.drawOptionByesDetail(remaining)),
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
