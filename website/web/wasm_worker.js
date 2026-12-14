/*
https://github.com/deakjahn/flutter_isolate_web <-- does not work
With rust wasm we need to import js modules instead of js script. Therefore we cannot use
the standard dart2js worker api
*/
import init, {create_run_sheet_for_double} from "./wasm/tournament_cards_generator.js";

self.addEventListener('message', async function(e) {
  var data = e.data;
  switch (data.command) {
    case 'start':
      await init();
      self.postMessage({"command":"init_ready"});
      break;
    case 'generateDouble':
      try {
        var bytes = create_run_sheet_for_double(data.data.numberOfPlayers, data.data.numberOfRounds, data.data.drawOption, data.data.numberOfTables, data.data.distributeOption, data.data.languageCode);
        self.postMessage({"command":"pdf_ready", "data": bytes});
      } catch (error) {
        // errors of the generator, e.g. no tables, are thrown as exceptions
        self.postMessage({"command":"pdf_error", "data": String(error)});
      }
      break;
    case 'stop':
      self.close();
      break;
    default:
  };
}, false);
