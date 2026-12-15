/// The drawn schedule and its quality, as the wasm module `create_plan` returns it.
class PlanStatistics {
  final int repeatedEncounters;
  final int unavoidableRepeatedEncounters;
  final int repeatedPartners;
  final int playersWithRepeatedEncounters;
  final int mostRepeatedEncountersOfAPlayer;
  final int fewestByes;
  final int mostByes;

  PlanStatistics.fromJson(Map<String, dynamic> json)
      : repeatedEncounters = json['repeatedEncounters'],
        unavoidableRepeatedEncounters = json['unavoidableRepeatedEncounters'],
        repeatedPartners = json['repeatedPartners'],
        playersWithRepeatedEncounters = json['playersWithRepeatedEncounters'],
        mostRepeatedEncountersOfAPlayer = json['mostRepeatedEncountersOfAPlayer'],
        fewestByes = json['fewestByes'],
        mostByes = json['mostByes'];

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
}
