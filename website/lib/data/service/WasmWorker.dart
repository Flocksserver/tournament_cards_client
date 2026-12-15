import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// One run of the generator in a module web worker (web/wasm_worker.js).
///
/// The worker is a module because the wasm-pack output is a JavaScript module, which the
/// dart2js worker api can not load. It answers every command with a message
/// `{command: <answer>, data: <result>}`.
class WasmWorker {
  /// Identifies the build, so that the browser cache does not mix the worker and the wasm module
  /// of an older build with this app (set by `make build-website`).
  static const String _build = String.fromEnvironment('BUILD_ID', defaultValue: 'dev');

  final web.Worker _worker = web.Worker('wasm_worker.js?v=$_build'.toJS, web.WorkerOptions(type: 'module'));
  final _answers = StreamController<_Answer>.broadcast();
  bool _terminated = false;

  WasmWorker() {
    _worker.onmessage = ((web.MessageEvent event) {
      final message = event.data as _Message;
      final command = message.command;
      if (command != null) {
        _answers.add(_Answer(command, message.data));
      }
    }).toJS;
    _worker.onerror = ((web.Event event) {
      _answers.add(_Answer('worker_error', null));
    }).toJS;
  }

  /// Sends `command` with `data` and waits for one of the `answers`, which completes with its
  /// command and data. Fails if the worker reports an error or is terminated.
  Future<(String, JSAny?)> send(String command, Map<String, Object?>? data, Set<String> answers) {
    final completer = Completer<(String, JSAny?)>();
    late StreamSubscription<_Answer> subscription;
    subscription = _answers.stream.listen((answer) {
      if (answers.contains(answer.command)) {
        subscription.cancel();
        completer.complete((answer.command, answer.data));
      } else if (answer.command == 'worker_error' || answer.command == 'terminated') {
        subscription.cancel();
        completer.completeError(StateError('wasm worker: ${answer.command}'));
      }
    });
    final message = <String, Object?>{'command': command};
    if (data != null) message['data'] = data;
    _worker.postMessage(message.jsify());
    return completer.future;
  }

  /// Initializes the wasm module.
  Future<void> start() => send('start', null, {'init_ready'});

  void terminate() {
    if (_terminated) return;
    _terminated = true;
    _worker.terminate();
    _answers.add(_Answer('terminated', null));
    _answers.close();
  }
}

/// A message of the worker.
extension type _Message(JSObject _) implements JSObject {
  external String? get command;
  external JSAny? get data;
}

class _Answer {
  final String command;
  final JSAny? data;

  _Answer(this.command, this.data);
}
