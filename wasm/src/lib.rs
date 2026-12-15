use social_tournament::double::DrawOption;
use social_tournament::pdf::language::Language;
use social_tournament::table::DistributionOption;
use social_tournament::{SocialTournament, TableConfig, TournamentConfig};
use wasm_bindgen::prelude::*;

/// Draws and distributes the tournament with the parameters of `create_pdf`.
fn tournament(
    tournament_type: usize,
    number_of_players: usize,
    number_of_rounds: usize,
    draw_option: usize,
    number_of_tables: usize,
    distribute_option: usize,
    player_names: Vec<String>,
) -> Result<SocialTournament, JsError> {
    let draw_option = match draw_option {
        1 => DrawOption::ForceDoubleOnly,
        2 => DrawOption::ValidCompositionsOnly,
        _ => DrawOption::AllInAction,
    };
    let distribution_option = match distribute_option {
        1 => DistributionOption::Evenly,
        _ => DistributionOption::FillUp,
    };
    let table_config = TableConfig { available_tables: number_of_tables, distribution_option: Some(distribution_option) };
    let mut tournament = SocialTournament::new(match tournament_type {
        1 => TournamentConfig::Single { number_of_players, number_of_rounds, table_config },
        _ => TournamentConfig::Double { number_of_players, number_of_rounds, draw_option: Some(draw_option), table_config },
    });
    tournament.set_player_names(player_names);
    tournament.draw()?;
    tournament.distribute()?;
    Ok(tournament)
}

fn language(language_code: &str) -> Language {
    match language_code {
        "de" => Language::DE,
        _ => Language::EN,
    }
}

/// A JSON string literal.
fn json_string(value: &str) -> String {
    let mut out = String::with_capacity(value.len() + 2);
    out.push('"');
    for c in value.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

/// The schedule and its quality as JSON, with the same parameters as `create_pdf`
/// (without the sheet type):
///
/// ```json
/// {
///   "statistics": {"repeatedEncounters": 0, "unavoidableRepeatedEncounters": 0, "repeatedPartners": 0,
///                  "playersWithRepeatedEncounters": 0, "mostRepeatedEncountersOfAPlayer": 0,
///                  "fewestByes": 0, "mostByes": 0, "matchesInLastSubRound": [4, 6]},
///   "rounds": [{"matches": [{"subRound": null, "table": 1, "sideA": ["Kreuz Ass"], "sideB": ["Pik Ass"]}],
///               "byes": ["Herz Ass"]}]
/// }
/// ```
///
/// Tables, rounds and sub-rounds are counted from 1. `matchesInLastSubRound` is the fewest and
/// most matches of a player in the last sub-round, `null` without sub-rounds. Players are named
/// by `player_names` (in the order of the player ids, already shuffled) or by their playing card.
#[wasm_bindgen]
#[allow(clippy::too_many_arguments)]
pub fn create_plan(
    tournament_type: usize,
    number_of_players: usize,
    number_of_rounds: usize,
    draw_option: usize,
    number_of_tables: usize,
    distribute_option: usize,
    language_code: String,
    player_names: Vec<String>,
) -> Result<String, JsError> {
    let tournament = tournament(tournament_type, number_of_players, number_of_rounds, draw_option, number_of_tables, distribute_option, player_names)?;
    let language = language(&language_code);
    let names: Vec<String> = (0..number_of_players).map(|p| json_string(&tournament.player_name(p, language))).collect();
    let side = |players: &[usize]| players.iter().map(|&p| names[p].as_str()).collect::<Vec<_>>().join(",");
    let s = tournament.statistics()?;
    let matches = tournament.matches()?;
    let byes = tournament.byes()?;
    let rounds: Vec<String> = byes.iter().enumerate().map(|(r, byes)| {
        let matches: Vec<String> = matches.iter().filter(|m| m.round_number == r).map(|m| {
            format!(
                r#"{{"subRound":{},"table":{},"sideA":[{}],"sideB":[{}]}}"#,
                m.sub_round.map_or("null".to_string(), |s| (s + 1).to_string()),
                m.table_number + 1,
                side(&m.side_a),
                side(&m.side_b)
            )
        }).collect();
        format!(r#"{{"matches":[{}],"byes":[{}]}}"#, matches.join(","), side(byes))
    }).collect();
    Ok(format!(
        r#"{{"statistics":{{"repeatedEncounters":{},"unavoidableRepeatedEncounters":{},"repeatedPartners":{},"playersWithRepeatedEncounters":{},"mostRepeatedEncountersOfAPlayer":{},"fewestByes":{},"mostByes":{},"matchesInLastSubRound":{}}},"rounds":[{}]}}"#,
        s.repeated_encounters,
        s.unavoidable_repeated_encounters,
        s.repeated_partners,
        s.players_with_repeated_encounters,
        s.most_repeated_encounters_of_a_player,
        s.fewest_byes,
        s.most_byes,
        s.matches_in_last_sub_round.map_or("null".to_string(), |(fewest, most)| format!("[{},{}]", fewest, most)),
        rounds.join(",")
    ))
}

/// Creates the sheets of a social tournament as PDF.
///
/// - `tournament_type`: 0 double, 1 single
/// - `sheet_type`: 0 route cards, 1 referee sheets
/// - `draw_option` (only doubles): 0 all in action, 1 force double only, 2 valid compositions only
/// - `distribute_option`: 0 fill up, 1 evenly
/// - `player_names`: names by player id (already shuffled), empty to use the playing cards
///
/// Errors (for example zero tables) are thrown as JavaScript exceptions.
#[wasm_bindgen]
#[allow(clippy::too_many_arguments)]
pub fn create_pdf(
    tournament_type: usize,
    sheet_type: usize,
    number_of_players: usize,
    number_of_rounds: usize,
    draw_option: usize,
    number_of_tables: usize,
    distribute_option: usize,
    language_code: String,
    player_names: Vec<String>,
) -> Result<Vec<u8>, JsError> {
    let mut tournament = tournament(tournament_type, number_of_players, number_of_rounds, draw_option, number_of_tables, distribute_option, player_names)?;
    let language = language(&language_code);
    match sheet_type {
        1 => tournament.create_referee_sheets_pdf(language)?,
        _ => tournament.create_route_cards_pdf(language)?,
    }
    Ok(tournament.pdf.unwrap_or_default())
}
