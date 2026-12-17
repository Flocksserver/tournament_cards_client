import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:tournament_cards_website/App.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/logic/GeneratorBLoC.dart';
import 'package:tournament_cards_website/domain/logic/WizardBLoC.dart';
import 'package:tournament_cards_website/domain/model/AbsoluteNavigationRequest.dart';
import 'package:tournament_cards_website/domain/model/AppError.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/StepNavigationResponse.dart';
import 'package:tournament_cards_website/domain/model/TournamentLink.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/ui/TTTheme.dart';
import 'package:tournament_cards_website/ui/herosection/HeroSectionWidget.dart';
import 'package:tournament_cards_website/ui/wizard/WizardStepper.dart';
import 'package:tournament_cards_website/ui/wizard/export/ExportStep.dart';
import 'package:tournament_cards_website/ui/wizard/players/PlayersStep.dart';
import 'package:tournament_cards_website/ui/wizard/rounds/RoundsStep.dart';
import 'package:tournament_cards_website/ui/wizard/singledouble/SingleDoubleStep.dart';
import 'package:tournament_cards_website/ui/wizard/tables/TablesStep.dart';

import 'Spinner.dart';

class HomePage extends StatefulWidget {
  HomePage() : super();

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late GeneratorBLoC _generatorBLoC;
  late WizardBLoC _wizardBLoC;

  PDFGeneration pdfGeneration = PDFGeneration(
    type: TournamentType.DOUBLE,
    sheetType: SheetType.ROUTE_CARD,
    numberOfPlayers: 40,
    numberOfRounds: 12,
    drawOption: 0,
    numberOfTables: 12,
    distributeOption: 0,
    languageCode: "de",
  );

  final _numberOfPlayersController = TextEditingController();
  final _numberOfRoundsController = TextEditingController();
  final _numberOfTablesController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _wizardBLoC = WizardBLoC();
    _generatorBLoC = GeneratorBLoC();
    _generatorBLoC.loadingStream.listen((event) {
      if (event) {
        Spinner.showProgress(context);
      } else {
        Spinner.hideProgress(context);
      }
    });
    _generatorBLoC.errorMessageStream.listen((event) {
      String msg = "";
      switch (event) {
        case AppError.WASM_ERROR:
          msg = AppLocalizations.of(context).errorWasm;
          break;
        case AppError.CALL_DOWNLOAD_ERROR:
          msg = AppLocalizations.of(context).errorDownload;
          break;
        case AppError.PDF_GEN_TIMEOUT:
          msg = AppLocalizations.of(context).errorTimeout;
          break;
        case AppError.NOT_ERROR:
          msg = AppLocalizations.of(context).errorNot;
          break;
      }
      Fluttertoast.showToast(
        msg: msg,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        webBgColor: '#000000',
        timeInSecForIosWeb: 3,
        webPosition: 'center',
      );
    });
    _generatorBLoC.pdfStream.listen((pdf) {
      _generatorBLoC.startDownloadSink.add(pdf);
    });
    _applyLink(TournamentLink.parse(Uri.base.queryParameters));
  }

  /// A deep link fills in the wizard; with players, rounds and tables it opens the last step.
  void _applyLink(TournamentLink link) {
    if (link.isEmpty) return;
    link.applyTo(pdfGeneration);
    if (link.players != null) _numberOfPlayersController.text = '${link.players}';
    if (link.rounds != null) _numberOfRoundsController.text = '${link.rounds}';
    if (link.tables != null) _numberOfTablesController.text = '${link.tables}';
    if (link.isComplete) {
      _wizardBLoC.absoluteNavigationSink.add(AbsoluteNavigationRequest(stepNumber: 4, pdfGeneration: pdfGeneration));
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 560;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeroSectionWidget(),
            Padding(
              padding: EdgeInsets.fromLTRB(narrow ? 12 : 20, 0, narrow ? 12 : 20, 48),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: TTTheme.maxTool),
                child: Container(
                  decoration: TTTheme.card(context),
                  padding: EdgeInsets.symmetric(vertical: narrow ? 4 : 12),
                  child: StreamBuilder<StepNavigationResponse>(
                    stream: _wizardBLoC.wizardStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        pdfGeneration = snapshot.data!.pdfGeneration;
                      }
                      if (_numberOfPlayersController.text == '') {
                        _numberOfPlayersController.text = '40';
                      }
                      pdfGeneration.numberOfPlayers = pdfGeneration.useNames
                          ? pdfGeneration.playerNames.length
                          : int.parse(_numberOfPlayersController.text);

                      if (_numberOfRoundsController.text == '') {
                        _numberOfRoundsController.text = '12';
                      }
                      pdfGeneration.numberOfRounds = int.parse(_numberOfRoundsController.text);

                      if (_numberOfTablesController.text == '') {
                        _numberOfTablesController.text = '10';
                      }
                      pdfGeneration.numberOfTables = int.parse(_numberOfTablesController.text);
                      pdfGeneration.languageCode = App.of(context)!.getLocale()!.languageCode;
                      return WizardStepper(
                        currentStep: snapshot.hasData ? snapshot.data!.currentStep : 0,
                        steps: [
                          SingleDoubleStep().build(context, 0, snapshot.hasData ? snapshot.data!.currentStep : 0, pdfGeneration),
                          PlayersStep().build(context, 1, snapshot.hasData ? snapshot.data!.currentStep : 0, pdfGeneration, _numberOfPlayersController),
                          RoundsStep().build(context, 2, snapshot.hasData ? snapshot.data!.currentStep : 0, pdfGeneration, _numberOfRoundsController),
                          TablesStep().build(context, 3, snapshot.hasData ? snapshot.data!.currentStep : 0, pdfGeneration, _numberOfTablesController),
                          ExportStep().build(context, 4, snapshot.hasData ? snapshot.data!.currentStep : 0, pdfGeneration),
                        ],
                        wizardBLoC: _wizardBLoC,
                        generatorBLoC: _generatorBLoC,
                        pdfModel: pdfGeneration,
                      );
                    }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _generatorBLoC.dispose();
    _wizardBLoC.dispose();
    _numberOfPlayersController.dispose();
    _numberOfRoundsController.dispose();
    _numberOfTablesController.dispose();
    super.dispose();
  }
}
