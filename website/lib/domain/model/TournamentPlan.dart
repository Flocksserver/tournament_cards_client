/// The drawn schedule and its quality, as the wasm module `create_plan` returns it.
class PlanStatistics {
  final int repeatedEncounters;
  final int unavoidableRepeatedEncounters;
  final int repeatedPartners;
  final int playersWithRepeatedEncounters;
  final int mostRepeatedEncountersOfAPlayer;
  final int fewestByes;
  final int mostByes;

  /// Fewest and most matches of a player in the last sub-round, null without sub-rounds.
  final (int, int)? matchesInLastSubRound;

  PlanStatistics.fromJson(Map<String, dynamic> json)
      : repeatedEncounters = json['repeatedEncounters'],
        unavoidableRepeatedEncounters = json['unavoidableRepeatedEncounters'],
        repeatedPartners = json['repeatedPartners'],
        playersWithRepeatedEncounters = json['playersWithRepeatedEncounters'],
        mostRepeatedEncountersOfAPlayer = json['mostRepeatedEncountersOfAPlayer'],
        fewestByes = json['fewestByes'],
        mostByes = json['mostByes'],
        matchesInLastSubRound = json['matchesInLastSubRound'] == null
            ? null
            : (json['matchesInLastSubRound'][0] as int, json['matchesInLastSubRound'][1] as int);

  /// Nobody meets anybody twice.
  bool get isPerfect => repeatedEncounters == 0;
}

class PlanMatch {
  /// Sub-round counted from 1, null if every round is played at once.
  final int? subRound;

  /// Table counted from 1.
  final int table;
  final List<String> sideA;
  final List<String> sideB;

  PlanMatch.fromJson(Map<String, dynamic> json)
      : subRound = json['subRound'],
        table = json['table'],
        sideA = List<String>.from(json['sideA']),
        sideB = List<String>.from(json['sideB']);
}

class PlanRound {
  final List<PlanMatch> matches;

  /// Players without a match in this round.
  final List<String> byes;

  PlanRound.fromJson(Map<String, dynamic> json)
      : matches = (json['matches'] as List).map((m) => PlanMatch.fromJson(m)).toList(),
        byes = List<String>.from(json['byes']);
}

class TournamentPlan {
  final PlanStatistics statistics;
  final List<PlanRound> rounds;

  TournamentPlan.fromJson(Map<String, dynamic> json)
      : statistics = PlanStatistics.fromJson(json['statistics']),
        rounds = (json['rounds'] as List).map((r) => PlanRound.fromJson(r)).toList();

  /// The schedule as CSV: a header line, then one line per match (round, sub-round, table,
  /// side A, side B; partners joined by " + ") and one per round with byes (`byeLabel` in the
  /// table column). Fields with the separator, quotes or line breaks are quoted.
  String toCsv({required String header, required String separator, required String byeLabel}) {
    String field(String value) {
      if (value.contains(separator) || value.contains('"') || value.contains('\n')) {
        return '"${value.replaceAll('"', '""')}"';
      }
      return value;
    }

    String line(List<String> fields) => fields.map(field).join(separator);
    final lines = <String>[header];
    for (var r = 0; r < rounds.length; r++) {
      for (final m in rounds[r].matches) {
        lines.add(line(['${r + 1}', m.subRound?.toString() ?? '', '${m.table}', m.sideA.join(' + '), m.sideB.join(' + ')]));
      }
      if (rounds[r].byes.isNotEmpty) {
        lines.add(line(['${r + 1}', '', byeLabel, rounds[r].byes.join(', '), '']));
      }
    }
    return lines.join('\r\n') + '\r\n';
  }
}
