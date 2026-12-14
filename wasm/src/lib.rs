use social_tournament::double::DrawOption;
use social_tournament::pdf::language::Language;
use social_tournament::table::DistributionOption;
use social_tournament::{SocialTournament, TableConfig, TournamentConfig};
use wasm_bindgen::prelude::*;

/// Creates the route cards of a social double tournament as PDF.
///
/// Errors (for example zero tables) are thrown as JavaScript exceptions.
#[wasm_bindgen]
pub fn create_run_sheet_for_double(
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
    let distribute_option = match distribute_option {
        1 => DistributionOption::Evenly,
        _ => DistributionOption::FillUp,
    };
    let language = match language_code.as_str() {
        "de" => Language::DE,
        _ => Language::EN,
    };

    let mut tournament = SocialTournament::new(TournamentConfig::Double {
        number_of_players,
        number_of_rounds,
        draw_option: Some(draw_option),
        table_config: TableConfig { available_tables: number_of_tables, distribution_option: Some(distribute_option) },
    });

    tournament.draw()?;
    tournament.distribute()?;
    tournament.create_route_cards_pdf(language)?;
    Ok(tournament.pdf.unwrap_or_default())
}
