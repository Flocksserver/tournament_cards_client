import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Language of the TT-Hub header (web/shell/tt-shell.js).
///
/// The shell owns the language: it picks it from `?lang=`, the last choice or
/// the browser language, exposes it as `window.TTShell.getLang()` and fires
/// `tt-lang` on window when the user switches. Without the shell German is used.
class ShellLanguage {
  static const supported = ['de', 'en'];

  static String current() {
    final shell = globalContext.getProperty<JSObject?>('TTShell'.toJS);
    final lang = shell?.callMethod<JSString?>('getLang'.toJS)?.toDart ?? '';
    return supported.contains(lang) ? lang : 'de';
  }

  /// Calls [onChange] with the new language code whenever the header switches.
  static void listen(void Function(String languageCode) onChange) {
    web.window.addEventListener(
      'tt-lang',
      ((web.Event _) => onChange(current())).toJS,
    );
  }
}
