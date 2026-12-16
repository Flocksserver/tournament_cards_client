import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppLocalizationsDelegate.dart';
import 'package:tournament_cards_website/domain/model/DownloadServiceResponse.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/TournamentPlan.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/domain/model/WasmServiceResponse.dart';
import 'package:tournament_cards_website/domain/repository/DownloadRepository.dart';
import 'package:tournament_cards_website/domain/repository/WasmRepository.dart';

/// Shows `child` in a German app with the localizations of the website.
Widget host(Widget child) => MaterialApp(
      locale: const Locale('de'),
      supportedLocales: const [Locale('de'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

PDFGeneration request({int players = 16, int rounds = 5, int tables = 3}) => PDFGeneration(
      type: TournamentType.DOUBLE,
      sheetType: SheetType.ROUTE_CARD,
      numberOfPlayers: players,
      numberOfRounds: rounds,
      drawOption: DrawOptions.allInAction,
      numberOfTables: tables,
      distributeOption: DistributeOptions.evenly,
      languageCode: 'de',
    );

/// The quality of a perfect plan, 1 to 4 matches in the last sub-round.
Map<String, dynamic> statisticsJson() => {
  'repeatedEncounters': 0,
  'unavoidableRepeatedEncounters': 0,
  'repeatedPartners': 0,
  'playersWithRepeatedEncounters': 0,
  'mostRepeatedEncountersOfAPlayer': 0,
  'fewestByes': 0,
  'mostByes': 0,
  'matchesInLastSubRound': [1, 4],
};

/// A plan with one round of two matches, the first players are the names of the request in
/// their current order, so a test sees when they are drawn again.
TournamentPlan planFor(PDFGeneration r) {
  final names = r.namesForGenerator.isEmpty ? List.generate(8, (i) => 'Karte ${i + 1}') : r.namesForGenerator;
  return TournamentPlan.fromJson({
    'statistics': statisticsJson(),
    'rounds': [
      {
        'matches': [
          {'subRound': 1, 'table': 1, 'sideA': [names[0], names[1]], 'sideB': [names[2], names[3]]},
          {'subRound': 2, 'table': 1, 'sideA': [names[4], names[5]], 'sideB': [names[6], names[7]]},
        ],
        'byes': <String>[],
      }
    ],
  });
}

/// Draws [planFor] at once and counts the requests.
class FakeWasm implements WasmRepository {
  final requests = <List<String>>[];

  @override
  Future<TournamentPlan?> getPlan(PDFGeneration request) async {
    requests.add(List.of(request.namesForGenerator));
    return planFor(request);
  }

  @override
  Future<WasmServiceResponse> getPDF(PDFGeneration request) => throw UnimplementedError();
}

/// Keeps the downloaded files.
class FakeDownload implements DownloadRepository {
  final files = <(String, String, Uint8List)>[];

  @override
  Future<DownloadServiceResponse> callDownload(Uint8List bytes, {String fileName = 'Tournament.pdf', String mimeType = 'application/pdf'}) async {
    files.add((fileName, mimeType, bytes));
    return DownloadServiceResponse(success: true);
  }
}
