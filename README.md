[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

# TTC Tournament Generator

**🎨 Flutter Web + 🏋️‍♂️ JS Web Worker API + 🦀 Rust and wasm-bindgen**

Single page application with a generator that helps you create awesome tournaments

This project is in an early alpha. Feel free to contribute or provide feedback by creating an issue.

You can find this website [here](https://tt.flocksserver.de/turnier/).

## Features

In five steps you get a PDF for your tournament:

1. **Tournament type:** single or double
2. **Players:** the number of players, drawn with playing cards (the default: shuffle the
   cards and deal them), or a list of names, which is shuffled the same way and printed on the
   sheets. For doubles with a number of players that is not divisible by 4 you choose
   between a single match / double with 3 players in every round or byes
3. **Rounds**
4. **Tables:** if a round needs more matches than tables, it is played in several passes.
   You choose between filling up the tables (e.g. 4 + 1) or splitting evenly (3 + 2).
   Everybody plays in the last pass about equally often
5. **Sheets:**
   * route cards: one card per player with a playing card as identity, every round shows
     table, partner and opponents
   * referee sheets: one sheet per match with fields for five sets, six on an A4 page

Before generating, a preview shows how good the draw is (repeated encounters, partners,
byes, waiting in the last pass) and the whole schedule, which can be downloaded as CSV.
All PDFs are available in German and English. Everything is calculated in the browser.

### Links with a setup

A link can fill in the wizard, e.g. from [TT-Hub](https://github.com/Flocksserver/tt-hub) or its MCP server:

```
https://tt.flocksserver.de/turnier/?type=doubles&players=22&rounds=6&tables=6
```

| Parameter | Values |
|---|---|
| `type` | `doubles`, `singles` |
| `players` | 2–200 |
| `rounds` | 1–50 |
| `tables` | 1–100 |
| `uneven` | `all_play`, `doubles_only` |
| `distribute` | `fill`, `even` |
| `sheet` | `route_cards`, `referee_sheets` |
| `lang` | `de`, `en` |

Every parameter is optional; invalid values are ignored.
With `players`, `rounds` and `tables` the wizard opens at the last step with the preview.
Names are not supported on purpose, because URLs end up in logs and browser histories.

### Website
![Website](website-screenshot.png)
### Route cards
![Route cards](tournament-screenshot.png)
### Referee sheets
<img src="referee-sheet-screenshot.png" alt="Referee sheets" width="450">

## Build

All important commands can be found in the [Makefile](Makefile). `make test-website` runs
`flutter analyze` and the tests of the website in Chrome, the workflow does the same before it
builds.

### Deployment

Every push to `master` builds the website for `/turnier/` and copies it to the TT-Hub server
([workflow](.github/workflows/website.yml)), there is nothing to deploy by hand. It goes live at
https://tt.flocksserver.de/turnier/, between the hub's header and footer. Pull requests only build it.
The deploy key (secret `DEPLOY_SSH_KEY`) can only write to that one folder on the server.
The old address `ttc-match-generator.flocksserver.de` redirects there, query included.

`make build-website` builds for `/`; `make build-website BASE_HREF=/turnier/` builds like the deploy.

### Prerequisite

You need the following dependencies installed:
* [rust](https://www.rust-lang.org/tools/install)
* [wasm-pack](https://rustwasm.github.io/wasm-pack/installer/)
* [flutter](https://flutter.dev/docs/get-started/install) 3.50 or newer (the version of the
  [workflow](.github/workflows/pages.yml))

## Related Dependencies

Two rust main packages are used to calculate the tournaments.
* [Social Tournament](https://github.com/Flocksserver/social_tournament)
* [Round Robin Tournament](https://github.com/Flocksserver/round_robin_tournament)

## License

Licensed under either of

* Apache License, Version 2.0, ([LICENSE-APACHE](https://github.com/Flocksserver/social_tournament/blob/master/LICENSE_APACHE) or https://www.apache.org/licenses/LICENSE-2.0)
* MIT license ([LICENSE-MIT](https://github.com/Flocksserver/social_tournament/blob/master/LICENSE_MIT) or https://opensource.org/licenses/MIT)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally
submitted for inclusion in the work by you, as defined in the Apache-2.0
license, shall be dual licensed as above, without any additional terms or
conditions.