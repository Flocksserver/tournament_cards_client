import 'dart:math';

import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';

/// Draw option for doubles if the number of players is not a multiple of 4.
/// The values are the ones of the wasm module.
class DrawOptions {
  /// Everybody plays: doubles with 3 players or single matches.
  static const int allInAction = 0;

  /// Only full doubles, the remaining players have a bye.
  static const int forceDoubleOnly = 1;
}

/// How the matches are distributed if there are more matches than tables.
class DistributeOptions {
  static const int fillUp = 0;
  static const int evenly = 1;
}

class PDFGeneration {
  TournamentType type;
  SheetType sheetType;
  int numberOfPlayers;
  int numberOfRounds;
  int drawOption;
  int numberOfTables;
  int distributeOption;
  String languageCode;

  /// The players are drawn with a list of names instead of playing cards.
  bool useNames = false;

  /// The names as entered, one per line.
  String namesText = '';

  /// The entered names in random order: player i gets `playerNames[i]`. Shuffled like the
  /// playing cards, otherwise the order of the list would decide who plays with whom.
  List<String> playerNames = [];

  /// Sets the names and shuffles them.
  void setNames(String text) {
    namesText = text;
    playerNames = parseNames(text);
    shuffleNames();
  }

  void shuffleNames() => playerNames.shuffle(Random.secure());

  /// The non-empty lines, trimmed.
  static List<String> parseNames(String text) =>
      text.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();

  /// Names that appear more than once.
  List<String> get duplicateNames {
    final seen = <String>{};
    return playerNames.where((name) => !seen.add(name)).toSet().toList()..sort();
  }

  /// The names for the generator, empty to use the playing cards.
  List<String> get namesForGenerator => useNames ? playerNames : const [];

  PDFGeneration(
      {required this.type,
      required this.sheetType,
      required this.numberOfPlayers,
      required this.numberOfRounds,
      required this.drawOption,
      required this.numberOfTables,
      required this.distributeOption,
      required this.languageCode});

  /// Players left over in a double tournament, 0 if all fit into doubles.
  int get remainingDoublePlayers => numberOfPlayers % 4;

  /// Number of matches in each round, the same way as social_tournament draws them.
  int get matchesPerRound {
    if (type == TournamentType.SINGLE) {
      return numberOfPlayers ~/ 2;
    }
    if (drawOption == DrawOptions.forceDoubleOnly) {
      return numberOfPlayers ~/ 4;
    }
    return (numberOfPlayers + 3) ~/ 4;
  }

  /// Number of matches in each sub-round of a round for the given distribute option,
  /// the same way as social_tournament distributes them.
  List<int> matchesPerSubRound(int numberOfTables, int option) {
    final matches = matchesPerRound;
    if (numberOfTables <= 0 || matches <= numberOfTables) {
      return [matches];
    }
    final subRounds = (matches + numberOfTables - 1) ~/ numberOfTables;
    final perSubRound = option == DistributeOptions.evenly ? (matches + subRounds - 1) ~/ subRounds : numberOfTables;
    final result = <int>[];
    for (var left = matches; left > 0; left -= perSubRound) {
      result.add(left < perSubRound ? left : perSubRound);
    }
    return result;
  }
}
