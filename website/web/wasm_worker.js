/*
https://github.com/deakjahn/flutter_isolate_web <-- does not work
With rust wasm we need to import js modules instead of js script. Therefore we cannot use
the standard dart2js worker api
*/
import init, {create_pdf, create_plan} from "./wasm/tournament_cards_generator.js";

self.addEventListener('message', async function(e) {
  var data = e.data;
  switch (data.command) {
    case 'start':
      await init();
      self.postMessage({"command":"init_ready"});
      break;
    case 'generate':
      try {
        var d = data.data;
        var bytes = create_pdf(d.tournamentType, d.sheetType, d.numberOfPlayers, d.numberOfRounds, d.drawOption, d.numberOfTables, d.distributeOption, d.languageCode);
        self.postMessage({"command":"pdf_ready", "data": bytes});
      } catch (error) {
        // errors of the generator, e.g. no tables, are thrown as exceptions
        self.postMessage({"command":"pdf_error", "data": String(error)});
      }
      break;
    case 'plan':
      try {
        var p = data.data;
        var json = create_plan(p.tournamentType, p.numberOfPlayers, p.numberOfRounds, p.drawOption, p.numberOfTables, p.distributeOption, p.languageCode);
        self.postMessage({"command":"plan_ready", "data": json});
      } catch (error) {
        self.postMessage({"command":"plan_error", "data": String(error)});
      }
      break;
    case 'stop':
      self.close();
      break;
    default:
  };
}, false);
