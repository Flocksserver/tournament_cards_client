import 'dart:async';
import 'dart:convert';
import 'dart:js';

import 'package:tournament_cards_website/domain/model/AppError.dart';
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/SheetType.dart';
import 'package:tournament_cards_website/domain/model/TournamentPlan.dart';
import 'package:tournament_cards_website/domain/model/TournamentType.dart';
import 'package:tournament_cards_website/domain/model/WasmServiceResponse.dart';
import 'package:tournament_cards_website/domain/repository/WasmRepository.dart';

class WasmService implements WasmRepository {
  Completer<bool> wasmInitCompleter = Completer();
  Completer<WasmServiceResponse> wasmPDFCompleter = Completer();

  Timer? timeout;

  void handleTimeout() {
    killWasm();
    wasmPDFCompleter.complete(WasmServiceResponse(success: false, error: AppError.PDF_GEN_TIMEOUT));
  }

  @override
  Future<bool> initWasm() {
    // https://fireship.io/snippets/using-js-with-flutter-web/
    context['init_ready'] = () {
      wasmInitCompleter.complete(true);
    };
    context['pdf_ready'] = (parameter) {
      if(timeout != null && timeout!.isActive){
        timeout!.cancel();
      }
      wasmPDFCompleter.complete(WasmServiceResponse(success: true, response: parameter));
      killWasm();
    };
    context['pdf_error'] = (message) {
      if(timeout != null && timeout!.isActive){
        timeout!.cancel();
      }
      print('PDF generation failed: $message');
      wasmPDFCompleter.complete(WasmServiceResponse(success: false, error: AppError.WASM_ERROR));
      killWasm();
    };
    context.callMethod('createWorker', []);
    JsObject.fromBrowserObject(context['wasm_worker']).callMethod('postMessage', [
      JsObject.jsify({'command': 'start'})
    ]);
    return wasmInitCompleter.future;
  }

  @override
  Future<WasmServiceResponse> getPDF(PDFGeneration request) async {
    wasmInitCompleter = Completer();
    wasmPDFCompleter = Completer();
    if(request.numberOfTables > 0){
      try{
        await initWasm();
        timeout = Timer(Duration(seconds: 60), handleTimeout);
        JsObject.fromBrowserObject(context['wasm_worker']).callMethod('postMessage', [
          JsObject.jsify({
            'command': 'generate',
            'data': JsObject.jsify({
              'tournamentType': request.type == TournamentType.SINGLE ? 1 : 0,
              'sheetType': request.sheetType == SheetType.REFEREE_SHEET ? 1 : 0,
              'numberOfPlayers': request.numberOfPlayers,
              'numberOfRounds': request.numberOfRounds,
              'drawOption': request.drawOption,
              'numberOfTables': request.numberOfTables,
              'distributeOption': request.distributeOption,
              'languageCode': request.languageCode,
            }),
          })
        ]);
      }catch (e){
        if(timeout != null && timeout!.isActive){
          timeout!.cancel();
        }
        wasmPDFCompleter.complete(WasmServiceResponse(success: false, error: AppError.WASM_ERROR));
      }
    }else{
      wasmPDFCompleter.complete(WasmServiceResponse(success: false, error: AppError.NOT_ERROR));
    }
    return wasmPDFCompleter.future;
  }

  @override
  void killWasm() {
    JsObject.fromBrowserObject(context['wasm_worker']).callMethod('postMessage', [
      JsObject.jsify({'command': 'stop'})
    ]);
    context['wasm_worker'].callMethod('terminate', []);
  }

  /// Worker of the plan preview, separate from the PDF worker so both can run at once.
  static const String _planWorker = 'plan_worker';
  Completer<TournamentPlan?>? _planCompleter;

  void _finishPlan(TournamentPlan? plan) {
    final completer = _planCompleter;
    _planCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(plan);
    }
    final worker = context[_planWorker];
    if (worker != null) {
      worker.callMethod('terminate', []);
      context[_planWorker] = null;
    }
  }

  @override
  Future<TournamentPlan?> getPlan(PDFGeneration request) {
    // a running request is cancelled
    _finishPlan(null);
    final completer = Completer<TournamentPlan?>();
    if (request.numberOfTables <= 0 || request.numberOfPlayers <= 0 || request.numberOfRounds <= 0) {
      completer.complete(null);
      return completer.future;
    }
    _planCompleter = completer;
    final timer = Timer(Duration(seconds: 60), () {
      if (identical(_planCompleter, completer)) _finishPlan(null);
    });
    context['${_planWorker}_init_ready'] = () {
      if (!identical(_planCompleter, completer)) return;
      JsObject.fromBrowserObject(context[_planWorker]).callMethod('postMessage', [
        JsObject.jsify({
          'command': 'plan',
          'data': {
            'tournamentType': request.type == TournamentType.SINGLE ? 1 : 0,
            'numberOfPlayers': request.numberOfPlayers,
            'numberOfRounds': request.numberOfRounds,
            'drawOption': request.drawOption,
            'numberOfTables': request.numberOfTables,
            'distributeOption': request.distributeOption,
            'languageCode': request.languageCode,
          },
        })
      ]);
    };
    context['${_planWorker}_plan_ready'] = (json) {
      if (!identical(_planCompleter, completer)) return;
      timer.cancel();
      TournamentPlan? plan;
      try {
        plan = TournamentPlan.fromJson(jsonDecode(json as String));
      } catch (e) {
        print('Plan could not be read: $e');
      }
      _finishPlan(plan);
    };
    context['${_planWorker}_plan_error'] = (message) {
      if (!identical(_planCompleter, completer)) return;
      timer.cancel();
      print('Plan generation failed: $message');
      _finishPlan(null);
    };
    context.callMethod('createWorker', [_planWorker]);
    JsObject.fromBrowserObject(context[_planWorker]).callMethod('postMessage', [
      JsObject.jsify({'command': 'start'})
    ]);
    return completer.future;
  }
}
