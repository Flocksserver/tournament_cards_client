import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tournament_cards_website/AppConstants.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/ui/wizard/OptionGroup.dart';

class PlayersStep {
  Step build(BuildContext context, int stepNumber, int currentStep, PDFGeneration pdfGeneration, TextEditingController numberOfPlayersController) {
    return Step(
      title: Text(AppLocalizations.of(context).titleStep1),
      content: _PlayersInput(pdfGeneration: pdfGeneration, numberOfPlayersController: numberOfPlayersController),
      isActive: currentStep >= stepNumber,
      state: currentStep == stepNumber ? StepState.editing : (currentStep > stepNumber ? StepState.complete : StepState.disabled),
    );
  }
}

/// Values of the draw mode question.
class _DrawMode {
  static const int cards = 0;
  static const int names = 1;
}

/// Number of players for the playing cards (the default) or a list of names, which is shuffled.
class _PlayersInput extends StatefulWidget {
  final PDFGeneration pdfGeneration;
  final TextEditingController numberOfPlayersController;

  _PlayersInput({required this.pdfGeneration, required this.numberOfPlayersController});

  @override
  _PlayersInputState createState() => _PlayersInputState();
}

class _PlayersInputState extends State<_PlayersInput> {
  late final TextEditingController _namesController = TextEditingController(text: widget.pdfGeneration.namesText);

  PDFGeneration get _model => widget.pdfGeneration;

  @override
  void initState() {
    super.initState();
    widget.numberOfPlayersController.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.numberOfPlayersController.removeListener(_rebuild);
    _namesController.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  int get _players => _model.useNames ? _model.playerNames.length : (int.tryParse(widget.numberOfPlayersController.text) ?? 0);

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final players = _players;
    final remaining = players % 4;
    return Column(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 8.0),
          child: Align(
            alignment: Alignment.center,
            child: Text(texts.step1Description),
          ),
        ),
        OptionGroup(
          question: texts.drawModeQuestion,
          initialValue: _model.useNames ? _DrawMode.names : _DrawMode.cards,
          onChanged: (v) => setState(() {
            _model.useNames = v == _DrawMode.names;
            _model.numberOfPlayers = _players;
          }),
          options: [
            OptionEntry(value: _DrawMode.cards, title: texts.drawModeCards, subtitle: texts.drawModeCardsDetail),
            OptionEntry(value: _DrawMode.names, title: texts.drawModeNames, subtitle: texts.drawModeNamesDetail),
          ],
        ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: _model.useNames ? _names(context) : _number(context),
          ),
        ),
        // only for doubles if not all players fit into doubles
        if (_model.type == TournamentType.DOUBLE && players >= 4 && remaining != 0)
          OptionGroup(
            key: ValueKey('draw_option_$players'),
            question: texts.drawOptionQuestion(players),
            initialValue: _model.drawOption == DrawOptions.forceDoubleOnly ? DrawOptions.forceDoubleOnly : DrawOptions.allInAction,
            onChanged: (v) => _model.drawOption = v,
            options: [
              OptionEntry(value: DrawOptions.allInAction, title: texts.drawOptionAllIn, subtitle: texts.drawOptionAllInDetail(remaining)),
              OptionEntry(value: DrawOptions.forceDoubleOnly, title: texts.drawOptionByes, subtitle: texts.drawOptionByesDetail(remaining)),
            ],
          ),
      ],
    );
  }

  Widget _number(BuildContext context) {
    return TextField(
      controller: widget.numberOfPlayersController,
      decoration: InputDecoration(labelText: AppLocalizations.of(context).numberOfPlayers),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget _names(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final duplicates = _model.duplicateNames;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _namesController,
          decoration: InputDecoration(
            labelText: texts.namesLabel,
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
            helperText: texts.namesShuffled,
            helperMaxLines: 2,
          ),
          keyboardType: TextInputType.multiline,
          minLines: 6,
          maxLines: 14,
          onChanged: (text) => setState(() {
            _model.setNames(text);
            _model.numberOfPlayers = _model.playerNames.length;
          }),
        ),
        Row(
          children: [
            Text(texts.namesCount(_model.playerNames.length), style: TextStyle(fontWeight: FontWeight.bold)),
            Spacer(),
            TextButton.icon(
              onPressed: _model.playerNames.length < 2 ? null : () => setState(_model.shuffleNames),
              style: TextButton.styleFrom(foregroundColor: AppConstants.mainColor),
              icon: Icon(Icons.shuffle),
              label: Text(texts.namesShuffle),
            ),
          ],
        ),
        if (duplicates.isNotEmpty)
          Text(texts.namesDuplicates(duplicates), style: TextStyle(color: Colors.orange.shade800)),
      ],
    );
  }
}
