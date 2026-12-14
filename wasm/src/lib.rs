use social_tournament::double::DrawOption;
use social_tournament::pdf::language::Language;
use social_tournament::table::DistributionOption;
use social_tournament::{SocialTournament, TableConfig, TournamentConfig};
use wasm_bindgen::prelude::*;

/// Creates the sheets of a social tournament as PDF.
///
/// - `tournament_type`: 0 double, 1 single
/// - `sheet_type`: 0 route cards, 1 referee sheets
/// - `draw_option` (only doubles): 0 all in action, 1 force double only, 2 valid compositions only
/// - `distribute_option`: 0 fill up, 1 evenly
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
) -> Result<Vec<u8>, JsError> {
    let draw_option = match draw_option {
        1 => DrawOption::ForceDoubleOnly,
        2 => DrawOption::ValidCompositionsOnly,
        _ => DrawOption::AllInAction,
    };
    let distribution_option = match distribute_option {
        1 => DistributionOption::Evenly,
        _ => DistributionOption::FillUp,
    };
    let language = match language_code.as_str() {
        "de" => Language::DE,
        _ => Language::EN,
    };
    let table_config = TableConfig { available_tables: number_of_tables, distribution_option: Some(distribution_option) };

    let mut tournament = SocialTournament::new(match tournament_type {
        1 => TournamentConfig::Single { number_of_players, number_of_rounds, table_config },
        _ => TournamentConfig::Double { number_of_players, number_of_rounds, draw_option: Some(draw_option), table_config },
    });

    tournament.draw()?;
    tournament.distribute()?;
    match sheet_type {
        1 => tournament.create_referee_sheets_pdf(language)?,
        _ => tournament.create_route_cards_pdf(language)?,
    }
    Ok(tournament.pdf.unwrap_or_default())
}
