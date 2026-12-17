import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';

/// A tournament setup from the page URL (deep link), e.g. from TT-Hub or its MCP server:
///
///   ?type=doubles&players=22&rounds=6&tables=6&uneven=all_play&distribute=fill&sheet=route_cards
///
/// Every parameter is optional; unknown or out-of-range values are ignored. Player names are
/// deliberately not supported: names in URLs end up in logs and browser histories.
class TournamentLink {
  static const int maxPlayers = 200;
  static const int maxRounds = 50;
  static const int maxTables = 100;

  final TournamentType? type;
  final int? players;
  final int? rounds;
  final int? tables;
  final int? drawOption;
  final int? distributeOption;
  final SheetType? sheet;

  const TournamentLink({this.type, this.players, this.rounds, this.tables, this.drawOption, this.distributeOption, this.sheet});

  static TournamentLink parse(Map<String, String> query) {
    return TournamentLink(
      type: const {'doubles': TournamentType.DOUBLE, 'singles': TournamentType.SINGLE}[query['type']],
      players: _int(query['players'], 2, maxPlayers),
      rounds: _int(query['rounds'], 1, maxRounds),
      tables: _int(query['tables'], 1, maxTables),
      drawOption: const {'all_play': DrawOptions.allInAction, 'doubles_only': DrawOptions.forceDoubleOnly}[query['uneven']],
      distributeOption: const {'fill': DistributeOptions.fillUp, 'even': DistributeOptions.evenly}[query['distribute']],
      sheet: const {'route_cards': SheetType.ROUTE_CARD, 'referee_sheets': SheetType.REFEREE_SHEET}[query['sheet']],
    );
  }

  static int? _int(String? value, int min, int max) {
    final n = int.tryParse(value ?? '');
    return n != null && n >= min && n <= max ? n : null;
  }

  bool get isEmpty =>
      type == null && players == null && rounds == null && tables == null && drawOption == null && distributeOption == null && sheet == null;

  /// Players, rounds and tables are given: the wizard can open at the last step.
  bool get isComplete => players != null && rounds != null && tables != null;

  /// Copies the given values into the model; the counts go into the text fields of the wizard.
  void applyTo(PDFGeneration generation) {
    if (type != null) generation.type = type!;
    if (players != null) generation.numberOfPlayers = players!;
    if (rounds != null) generation.numberOfRounds = rounds!;
    if (tables != null) generation.numberOfTables = tables!;
    if (drawOption != null) generation.drawOption = drawOption!;
    if (distributeOption != null) generation.distributeOption = distributeOption!;
    if (sheet != null) generation.sheetType = sheet!;
  }
}
