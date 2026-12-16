import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/TournamentPlan.dart';

import 'helpers.dart';

void main() {
  group('names', () {
    test('blank lines are ignored and the names trimmed', () {
      expect(PDFGeneration.parseNames(' Anna \n\n  \nBen\r\nCarla'), ['Anna', 'Ben', 'Carla']);
    });

    test('the names are shuffled, none is lost', () {
      final r = request();
      final names = List.generate(30, (i) => 'Spieler $i');
      r.setNames(names.join('\n'));
      expect(r.playerNames.toSet(), names.toSet());
      expect(r.playerNames, hasLength(30));
      // 30! orders: the chance to keep the order of the list is negligible
      expect(r.playerNames, isNot(names));
    });

    test('duplicates are found once each', () {
      final r = request()..setNames('Anna\nBen\nAnna\nCarla\nBen\nAnna');
      expect(r.duplicateNames, ['Anna', 'Ben']);
    });

    test('the generator only gets the names with a name list', () {
      final r = request()..setNames('Anna\nBen');
      expect(r.namesForGenerator, isEmpty);
      r.useNames = true;
      expect(r.namesForGenerator.toSet(), {'Anna', 'Ben'});
    });
  });

  group('CSV', () {
    test('one line per match, partners joined, fields with the separator quoted', () {
      final r = request()
        ..useNames = true
        ..playerNames = ['Anna', 'Ben', 'Carla', 'Dora; Jr.', 'Emil', 'Frieda', 'Gustav', 'Hanna "H"'];
      final csv = planFor(r).toCsv(header: 'Runde;Teil;Tisch;Seite A;Seite B', separator: ';', byeLabel: 'Pause');
      expect(
        csv,
        'Runde;Teil;Tisch;Seite A;Seite B\r\n'
        '1;1;1;Anna + Ben;"Carla + Dora; Jr."\r\n'
        '1;2;1;Emil + Frieda;"Gustav + Hanna ""H"""\r\n',
      );
    });

    test('byes get their own line', () {
      final plan = TournamentPlan.fromJson({
        'statistics': statisticsJson(),
        'rounds': [
          {
            'matches': [
              {'subRound': null, 'table': 2, 'sideA': ['A'], 'sideB': ['B']}
            ],
            'byes': ['C', 'D'],
          }
        ],
      });
      expect(plan.toCsv(header: 'h', separator: ',', byeLabel: 'Bye'), 'h\r\n1,,2,A,B\r\n1,,Bye,"C, D",\r\n');
    });
  });

  test('every language has the same texts and placeholders', () {
    final values = AppLocalizations.values;
    final placeholders = RegExp(r'\{\w+\}');
    Set<String> of(String text) => placeholders.allMatches(text).map((m) => m.group(0)!).toSet();
    final reference = values['en']!;
    for (final language in values.keys) {
      expect(values[language]!.keys.toSet(), reference.keys.toSet(), reason: language);
      for (final key in reference.keys) {
        expect(of(values[language]![key]!), of(reference[key]!), reason: '$language $key');
      }
    }
  });
}
