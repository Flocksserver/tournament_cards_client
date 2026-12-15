import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tournament_cards_website/AppConstants.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/Injector.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/TournamentPlan.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';

/// Draws the tournament in the background and shows its quality and, on request, the schedule.
/// Give it a key that changes with the parameters, a new state draws again.
class PlanPreview extends StatefulWidget {
  final PDFGeneration request;

  PlanPreview({Key? key, required this.request}) : super(key: key);

  /// A key for the parameters that change the schedule.
  static Key keyFor(PDFGeneration r) => ValueKey(
      '${r.type}-${r.numberOfPlayers}-${r.numberOfRounds}-${r.drawOption}-${r.numberOfTables}-${r.distributeOption}-${r.languageCode}'
      '-${Object.hashAll(r.namesForGenerator)}');

  @override
  _PlanPreviewState createState() => _PlanPreviewState();
}

class _PlanPreviewState extends State<PlanPreview> {
  late Future<TournamentPlan?> _plan;

  @override
  void initState() {
    super.initState();
    _plan = Injector().wasmService.getPlan(widget.request);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FutureBuilder<TournamentPlan?>(
      future: _plan,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _box(
            color: Colors.grey.shade100,
            icon: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            lines: [texts.planLoading],
          );
        }
        final plan = snapshot.data;
        if (plan == null) {
          return _box(color: Colors.grey.shade100, icon: Icon(Icons.info_outline, color: Colors.grey), lines: [texts.planFailed]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _quality(context, plan.statistics),
            _schedule(context, plan),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _downloadCsv(context, plan),
                style: TextButton.styleFrom(foregroundColor: AppConstants.mainColor, padding: EdgeInsets.zero),
                icon: Icon(Icons.table_view),
                label: Text(texts.planCsv),
              ),
            ),
          ],
        );
      },
    );
  }

  void _downloadCsv(BuildContext context, TournamentPlan plan) {
    final texts = AppLocalizations.of(context);
    final csv = plan.toCsv(header: texts.csvHeader, separator: texts.csvSeparator, byeLabel: texts.planBye);
    // with a byte order mark, so that Excel reads the umlauts
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);
    Injector().downloadService.callDownload(bytes, fileName: 'Tournament.csv', mimeType: 'text/csv;charset=utf-8');
  }

  Widget _quality(BuildContext context, PlanStatistics s) {
    final texts = AppLocalizations.of(context);
    final lines = <String>[];
    if (s.isPerfect) {
      lines.add(texts.planPerfect);
    } else {
      lines.add(texts.planRepeated(s.repeatedEncounters));
      if (s.unavoidableRepeatedEncounters > 0) {
        lines.add(texts.planUnavoidable(s.unavoidableRepeatedEncounters));
      }
      lines.add(texts.planRepeatedPlayers(s.playersWithRepeatedEncounters, widget.request.numberOfPlayers, s.mostRepeatedEncountersOfAPlayer));
    }
    if (widget.request.type == TournamentType.DOUBLE) {
      lines.add(s.repeatedPartners == 0 ? texts.planPartnersNever : texts.planPartnersRepeated(s.repeatedPartners));
    }
    if (s.mostByes > 0) {
      lines.add(texts.planByes(s.fewestByes, s.mostByes));
    }
    final lastSubRound = s.matchesInLastSubRound;
    if (lastSubRound != null) {
      lines.add(texts.planLastSubRound(lastSubRound.$1, lastSubRound.$2));
    }
    final good = s.isPerfect || s.repeatedEncounters == s.unavoidableRepeatedEncounters;
    return _box(
      color: good ? AppConstants.mainColor.shade50 : Colors.orange.shade50,
      icon: Icon(good ? Icons.check_circle : Icons.info, color: good ? AppConstants.mainColor : Colors.orange),
      lines: lines,
    );
  }

  Widget _box({required Color color, required Widget icon, required List<String> lines}) {
    return Container(
      margin: EdgeInsets.only(top: 24),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < lines.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(lines[i], style: i == 0 ? TextStyle(fontWeight: FontWeight.bold) : null),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _schedule(BuildContext context, TournamentPlan plan) {
    final texts = AppLocalizations.of(context);
    String side(List<String> players) => players.join(' + ');
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(texts.planShow),
      children: [
        for (var r = 0; r < plan.rounds.length; r++)
          Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.planRound(r + 1), style: TextStyle(fontWeight: FontWeight.bold)),
                for (final m in plan.rounds[r].matches)
                  Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(
                            m.subRound == null ? texts.planTable(m.table) : '${texts.planTable(m.table)}, ${texts.planPart(m.subRound!)}',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                        Expanded(child: Text('${side(m.sideA)}  –  ${side(m.sideB)}')),
                      ],
                    ),
                  ),
                if (plan.rounds[r].byes.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 130, child: Text(texts.planBye, style: TextStyle(color: Colors.black54))),
                        Expanded(child: Text(plan.rounds[r].byes.join(', '))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
