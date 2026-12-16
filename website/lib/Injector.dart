import 'package:flutter/foundation.dart';

import 'data/service/DownloadService.dart';
import 'data/service/WasmService.dart';
import 'domain/repository/DownloadRepository.dart';
import 'domain/repository/WasmRepository.dart';

class Injector {
  static final Injector _singleton = Injector._internal();

  factory Injector() => _singleton;

  Injector._internal();

  // ------------- Services

  // created on first use, so that tests can replace them before
  late WasmRepository _wasmService = WasmService();

  WasmRepository get wasmService {
    return _wasmService;
  }

  late DownloadRepository _downloadService = DownloadService();

  DownloadRepository get downloadService {
    return _downloadService;
  }

  /// Replaces the services, for tests that can not load the wasm module.
  @visibleForTesting
  void replace({WasmRepository? wasmService, DownloadRepository? downloadService}) {
    if (wasmService != null) _wasmService = wasmService;
    if (downloadService != null) _downloadService = downloadService;
  }
}