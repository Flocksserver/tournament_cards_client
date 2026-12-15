/*
https://github.com/deakjahn/flutter_isolate_web <-- does not work
With rust wasm we need to import js modules instead of js script. Therefore we cannot use
the standard dart2js worker api
*/
// The page starts the worker as wasm_worker.js?v=<build>. The same query is added to the wasm
// module and its glue code, so a browser cache never mixes files of different builds.
const version = self.location.search;
let create_pdf, create_plan;

self.addEventListener('message', async function(e) {
  var data = e.data;
  switch (data.command) {
    case 'start':
      const wasm = await import("./wasm/tournament_cards_generator.js" + version);
      await wasm.default({module_or_path: "./wasm/tournament_cards_generator_bg.wasm" + version});
      ({create_pdf, create_plan} = wasm);
      self.postMessage({"command":"init_ready"});
      break;
    case 'generate':
      try {
        var d = data.data;
        var bytes = create_pdf(d.tournamentType, d.sheetType, d.numberOfPlayers, d.numberOfRounds, d.drawOption, d.numberOfTables, d.distributeOption, d.languageCode, d.playerNames || []);
        self.postMessage({"command":"pdf_ready", "data": bytes});
      } catch (error) {
        // errors of the generator, e.g. no tables, are thrown as exceptions
        self.postMessage({"command":"pdf_error", "data": String(error)});
      }
      break;
    case 'plan':
      try {
        var p = data.data;
        var json = create_plan(p.tournamentType, p.numberOfPlayers, p.numberOfRounds, p.drawOption, p.numberOfTables, p.distributeOption, p.languageCode, p.playerNames || []);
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
