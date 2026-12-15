import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:tournament_cards_website/data/service/WasmWorker.dart';
import 'package:tournament_cards_website/domain/model/AppError.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/TournamentPlan.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/domain/model/WasmServiceResponse.dart';
import 'package:tournament_cards_website/domain/repository/WasmRepository.dart';

class WasmService implements WasmRepository {
  static const Duration _timeout = Duration(seconds: 60);

  /// Parameters of the generator, shared by the PDF and the plan.
  Map<String, Object?> _parameters(PDFGeneration request) => {
        'tournamentType': request.type == TournamentType.SINGLE ? 1 : 0,
        'numberOfPlayers': request.numberOfPlayers,
        'numberOfRounds': request.numberOfRounds,
        'drawOption': request.drawOption,
        'numberOfTables': request.numberOfTables,
        'distributeOption': request.distributeOption,
        'languageCode': request.languageCode,
        'playerNames': request.namesForGenerator,
      };

  @override
  Future<WasmServiceResponse> getPDF(PDFGeneration request) async {
    if (request.numberOfTables <= 0) {
      return WasmServiceResponse(success: false, error: AppError.NOT_ERROR);
    }
    final worker = WasmWorker();
    try {
      await worker.start().timeout(_timeout);
      final data = _parameters(request)..['sheetType'] = request.sheetType == SheetType.REFEREE_SHEET ? 1 : 0;
      final (answer, result) = await worker.send('generate', data, {'pdf_ready', 'pdf_error'}).timeout(_timeout);
      if (answer == 'pdf_ready') {
        return WasmServiceResponse(success: true, response: (result as JSUint8Array).toDart);
      }
      print('PDF generation failed: ${(result as JSString?)?.toDart}');
      return WasmServiceResponse(success: false, error: AppError.WASM_ERROR);
    } on TimeoutException {
      return WasmServiceResponse(success: false, error: AppError.PDF_GEN_TIMEOUT);
    } catch (e) {
      print('PDF generation failed: $e');
      return WasmServiceResponse(success: false, error: AppError.WASM_ERROR);
    } finally {
      worker.terminate();
    }
  }

  /// Worker of the running plan preview, separate from the PDF so both can run at once.
  WasmWorker? _planWorker;

  @override
  Future<TournamentPlan?> getPlan(PDFGeneration request) async {
    // a running request is cancelled and gives null
    _planWorker?.terminate();
    _planWorker = null;
    if (request.numberOfTables <= 0 || request.numberOfPlayers <= 0 || request.numberOfRounds <= 0) {
      return null;
    }
    final worker = WasmWorker();
    _planWorker = worker;
    try {
      await worker.start().timeout(_timeout);
      final (answer, result) = await worker.send('plan', _parameters(request), {'plan_ready', 'plan_error'}).timeout(_timeout);
      final text = (result as JSString?)?.toDart;
      if (answer == 'plan_ready' && text != null) {
        return TournamentPlan.fromJson(jsonDecode(text));
      }
      print('Plan generation failed: $text');
      return null;
    } catch (e) {
      // cancelled by a newer request, timed out or not readable
      if (identical(_planWorker, worker)) print('Plan generation failed: $e');
      return null;
    } finally {
      worker.terminate();
      if (identical(_planWorker, worker)) _planWorker = null;
    }
  }
}
