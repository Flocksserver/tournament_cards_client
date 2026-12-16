import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/Injector.dart';
import 'package:tournament_cards_website/ui/wizard/export/PlanPreview.dart';
import 'package:tournament_cards_website/ui/wizard/players/PlayersStep.dart';

import 'helpers.dart';

void main() {
  late FakeWasm wasm;
  late FakeDownload download;

  setUp(() {
    wasm = FakeWasm();
    download = FakeDownload();
    Injector().replace(wasmService: wasm, downloadService: download);
  });

  group('players step', () {
    Widget players(r, TextEditingController number) =>
        host(Builder(builder: (context) => PlayersStep().build(context, 1, 1, r, number).content));

    testWidgets('the playing cards are the default', (tester) async {
      final r = request();
      await tester.pumpWidget(players(r, TextEditingController(text: '16')));
      expect(find.text('Mit Spielkarten (Standard)'), findsOneWidget);
      expect(find.text('Anzahl Spieler'), findsOneWidget);
      expect(find.text('Namen, einer pro Zeile'), findsNothing);
      expect(r.useNames, isFalse);
    });

    testWidgets('a name list sets the number of players and shows duplicates', (tester) async {
      final r = request();
      await tester.pumpWidget(players(r, TextEditingController(text: '16')));
      await tester.tap(find.text('Mit einer Namensliste'));
      await tester.pumpAndSettle();
      expect(r.useNames, isTrue);

      await tester.enterText(find.byType(TextField), 'Anna\nBen\n\nAnna\nCarla\nDora');
      await tester.pump();
      expect(find.text('5 Spieler'), findsOneWidget);
      expect(r.numberOfPlayers, 5);
      expect(find.textContaining('mehrfach'), findsOneWidget);
      // 5 players are not a multiple of 4: the question for the remaining player appears
      expect(find.textContaining('5 Spieler'), findsWidgets);
    });

    testWidgets('back to the playing cards uses the number again', (tester) async {
      final r = request()
        ..useNames = true
        ..setNames('Anna\nBen\nCarla\nDora');
      await tester.pumpWidget(players(r, TextEditingController(text: '12')));
      await tester.tap(find.text('Mit Spielkarten (Standard)'));
      await tester.pumpAndSettle();
      expect(r.useNames, isFalse);
      expect(r.numberOfPlayers, 12);
      expect(r.namesForGenerator, isEmpty);
    });
  });

  group('preview', () {
    testWidgets('shows the quality and no draw again with playing cards', (tester) async {
      await tester.pumpWidget(host(PlanPreview(request: request())));
      await tester.pumpAndSettle();
      expect(find.text('Perfekt: Niemand trifft jemanden zweimal.'), findsOneWidget);
      expect(find.textContaining('1 bis 4'), findsOneWidget);
      expect(find.text('Neu auslosen'), findsNothing);
    });

    testWidgets('drawing again shows the new draw in the open schedule', (tester) async {
      final r = request()
        ..useNames = true
        ..setNames(List.generate(16, (i) => 'Spieler ${i + 1}').join('\n'));
      await tester.pumpWidget(host(PlanPreview(request: r)));
      await tester.pumpAndSettle();
      expect(find.text('Runde 1'), findsNothing, reason: 'the schedule starts closed');

      await tester.tap(find.text('Neu auslosen'));
      await tester.pumpAndSettle();
      expect(wasm.requests, hasLength(2));
      expect(wasm.requests[1], isNot(wasm.requests[0]));
      expect(find.text('Runde 1'), findsOneWidget, reason: 'the schedule opens after drawing again');
      expect(find.textContaining(wasm.requests[1][0]), findsWidgets);
      expect(find.textContaining('Auslosung Nr. 2'), findsOneWidget);

      await tester.tap(find.text('Neu auslosen'));
      await tester.pumpAndSettle();
      expect(find.text('Runde 1'), findsOneWidget);
      expect(find.textContaining('Auslosung Nr. 3'), findsOneWidget);
    });

    testWidgets('downloads the schedule as CSV with a byte order mark', (tester) async {
      final r = request()
        ..useNames = true
        ..playerNames = ['Ännchen', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];
      await tester.pumpWidget(host(PlanPreview(request: r)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plan als CSV herunterladen'));
      await tester.pump();

      expect(download.files, hasLength(1));
      final (name, mime, bytes) = download.files.single;
      expect(name, 'Tournament.csv');
      expect(mime, startsWith('text/csv'));
      expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
      final csv = utf8.decode(bytes.skip(3).toList());
      expect(csv.split('\r\n')[1], '1;1;1;Ännchen + B;C + D');
    });
  });
}
