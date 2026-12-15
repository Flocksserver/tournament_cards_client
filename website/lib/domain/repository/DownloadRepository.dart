
import 'dart:typed_data';

import 'package:tournament_cards_website/domain/model/DownloadServiceResponse.dart';

abstract class DownloadRepository{
  /// Saves `bytes` as a file with the given name and MIME type.
  Future<DownloadServiceResponse> callDownload(Uint8List bytes, {String fileName = 'Tournament.pdf', String mimeType = 'application/pdf'});
}