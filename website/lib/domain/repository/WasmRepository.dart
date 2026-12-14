
import 'package:tournament_cards_website/domain/model/PDFGeneration.dart';
import 'package:tournament_cards_website/domain/model/WasmServiceResponse.dart';

abstract class WasmRepository{
  Future<WasmServiceResponse> getPDF(PDFGeneration request);
  void initWasm();
  void killWasm();
}