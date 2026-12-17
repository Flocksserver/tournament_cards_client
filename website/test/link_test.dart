import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/TournamentLink.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';

import 'helpers.dart';

void main() {
  test('a full link sets every option and opens the last step', () {
    final link = TournamentLink.parse(Uri.parse(
            '/?type=singles&players=22&rounds=6&tables=6&uneven=doubles_only&distribute=even&sheet=referee_sheets')
        .queryParameters);
    expect(link.isComplete, isTrue);
    final r = request()..type = TournamentType.DOUBLE;
    link.applyTo(r);
    expect(r.type, TournamentType.SINGLE);
    expect([r.numberOfPlayers, r.numberOfRounds, r.numberOfTables], [22, 6, 6]);
    expect(r.drawOption, DrawOptions.forceDoubleOnly);
    expect(r.distributeOption, DistributeOptions.evenly);
    expect(r.sheetType, SheetType.REFEREE_SHEET);
  });

  test('no link changes nothing', () {
    final link = TournamentLink.parse(Uri.parse('/?lang=en').queryParameters);
    expect(link.isEmpty, isTrue);
    expect(link.isComplete, isFalse);
  });

  test('invalid values are ignored, valid ones kept', () {
    final link = TournamentLink.parse(
        Uri.parse('/?type=quads&players=1000&rounds=0&tables=x&uneven=valid_only&distribute=even').queryParameters);
    expect([link.type, link.players, link.rounds, link.tables, link.drawOption], [null, null, null, null, null]);
    expect(link.distributeOption, DistributeOptions.evenly);
    expect(link.isComplete, isFalse);
    final r = request(players: 16, rounds: 5, tables: 3);
    link.applyTo(r);
    expect([r.numberOfPlayers, r.numberOfRounds, r.numberOfTables], [16, 5, 3]);
  });
}
