
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/TournamentPlan.dart';
import 'package:tournament_cards_website/domain/model/WasmServiceResponse.dart';

abstract class WasmRepository{
  Future<WasmServiceResponse> getPDF(PDFGeneration request);

  /// The schedule and its quality, null if it can not be drawn (for example without tables).
  /// A new request cancels a running one, which then gives null.
  Future<TournamentPlan?> getPlan(PDFGeneration request);
  void initWasm();
  void killWasm();
}