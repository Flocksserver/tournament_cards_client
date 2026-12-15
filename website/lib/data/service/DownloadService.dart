import 'dart:js_interop';
import 'dart:typed_data';

import 'package:tournament_cards_website/domain/model/AppError.dart';
import 'package:tournament_cards_website/domain/model/DownloadServiceResponse.dart';
import 'package:tournament_cards_website/domain/repository/DownloadRepository.dart';
import 'package:web/web.dart' as web;

class DownloadService implements DownloadRepository {
  @override
  Future<DownloadServiceResponse> callDownload(Uint8List bytes, {String fileName = 'Tournament.pdf', String mimeType = 'application/pdf'}) async {
    try {
      final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType));
      final url = web.URL.createObjectURL(blob);
      final link = web.HTMLAnchorElement()
        ..href = url
        ..download = fileName;
      web.document.body!.append(link);
      link.click();
      link.remove();
      // the browser has read the blob when the click is handled
      Future.delayed(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
      return DownloadServiceResponse(success: true);
    } catch (e) {
      return DownloadServiceResponse(success: false, error: AppError.CALL_DOWNLOAD_ERROR);
    }
  }
}
