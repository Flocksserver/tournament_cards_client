import 'package:material_ui/material_ui.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'title': 'TT(C) Match Generator',
      'welcome_title': 'Welcome!',
      'welcome_subtitle': 'Generate great sheets for your TT tournament',
      'welcome_content1': 'On this page you will find a generator, with the help of which you can create route cards or referee sheets for single or double tournaments in 5 steps. The focus is on as much variety as possible in opponents and teammates. The project is currently under construction and it is not impossible that you will find a bug or that there are still improvements to the algorithms. Feel free to write me if you have any',
      'feedback': 'feedback',
      'imprint': 'Imprint',
      'privacy': 'Privacy',
      'welcome_content2': '.',
      'title_step0': 'Tournament type',
      'step0_description': 'Would you like to play a singles or doubles tournament? Choose an option.',
      'single': 'Single',
      'double': 'Double',
      'title_step1': 'Players',
      'step1_description': 'How many people do you want to play the tournament with?',
      'number_of_players': 'Number of players',
      'title_step2': 'Rounds',
      'step2_description': 'What is the maximum number of rounds you want to play?',
      'number_of_rounds': 'Number of rounds',
      'title_step3': 'Tables',
      'step3_description': 'What is the maximum number of tables you can provide?',
      'number_of_tables': 'Available tables',
      'title_step4': 'Sheet',
      'step4_description': 'Do you need a route card for each player or a referee sheet for each match? Choose an option.',
      'route_card': 'Route Card',
      'draw_option_question': 'With {players} players not everybody fits into a double. What should happen?',
      'draw_option_all_in': 'Everybody plays',
      'draw_option_all_in_1': 'Each round one single and one double with 3 players',
      'draw_option_all_in_2': 'Each round one single',
      'draw_option_all_in_3': 'Each round one double with 3 players',
      'draw_option_byes': 'Only full doubles',
      'draw_option_byes_one': 'Each round 1 player has a bye',
      'draw_option_byes_more': 'Each round {byes} players have a bye',
      'distribute_question': '{matches} matches per round but only {tables} tables: every round is played in {subRounds} parts. How should the matches be distributed?',
      'distribute_fill_up': 'Use all tables',
      'distribute_evenly': 'Evenly',
      'matches_per_sub_round': 'Matches per part: {matches}',
      'referee_sheet': 'Referee Sheet',
      'button_next': 'NEXT',
      'button_back': 'BACK',
      'button_gen': 'GENERATE',
      'error_wasm': 'Error calling PDF generation - please contact Marcel Kaufmann.',
      'error_download': 'Error downloading PDF - please contact Marcel Kaufmann.',
      'error_not': 'If you have no tables - playing a tournament is not possible.',
      'error_timeout': 'The generation encountered a timeout. Your parameters are too hard to solve and not suitable to find an adequate solution in reasonable time.',
      'plan_loading': 'Drawing the schedule ...',
      'plan_failed': 'The schedule could not be drawn.',
      'plan_perfect': 'Perfect: nobody meets anybody twice.',
      'plan_repeated': '{count} repeated encounters.',
      'plan_repeated_one': '1 repeated encounter.',
      'plan_unavoidable': 'At least {unavoidable} of them can not be avoided with these numbers.',
      'plan_repeated_players': '{players} of {all} players are affected, nobody more than {most} times.',
      'plan_partners_never': 'Nobody plays with the same partner twice.',
      'plan_partners_repeated': '{count} repeated partnerships.',
      'plan_byes_equal': 'Every player has {byes} byes.',
      'plan_byes_range': 'Byes per player: {fewest} to {most}.',
      'plan_show': 'Show schedule',
      'plan_round': 'Round {round}',
      'plan_table': 'Table {table}',
      'plan_part': 'part {part}',
      'plan_bye': 'Bye',
      'draw_mode_question': 'How are the players drawn?',
      'draw_mode_cards': 'With playing cards (default)',
      'draw_mode_cards_detail': 'You shuffle the cards and deal them to the players. Everybody finds their schedule by their card.',
      'draw_mode_names': 'With a list of names',
      'draw_mode_names_detail': 'The names are shuffled at random, like the cards, and printed on the sheets.',
      'names_label': 'Names, one per line',
      'names_count': '{count} players',
      'names_duplicates': 'Some names appear more than once: {names}',
      'names_shuffle': 'Draw again',
      'names_drawn': 'Drawn again: draw no. {draw}. The PDF uses this draw.',
      'names_shuffled': 'The order of the list does not matter: the names are shuffled. You can draw again in the preview of the last step.',
      'plan_last_sub_round_equal': 'Every player plays {most} times in the last part of a round.',
      'plan_last_sub_round_range': 'Matches in the last part of a round per player: {fewest} to {most}.',
      'plan_csv': 'Download schedule as CSV',
      'csv_header': 'Round,Part,Table,Side A,Side B',
      'csv_separator': ',',
  },
    'de': {
      'title': 'TT(C) Match Generator',
      'welcome_title': 'Willkommen!',
      'welcome_subtitle': 'Generiere dir passende Zettel für dein TT-Turnier',
      'welcome_content1': 'Auf dieser Seite findest du einen Generator, mit dessen Hilfe du dir in 5 Schritten Laufzettel oder Schiedsrichterzettel zu Einzel- oder Doppelturnieren erstellen kannst. Der Fokus liegt dabei auf möglichst großer Abwechslung in den Gegnern und Mitspielern. Das Projekt befindet sich aktuell im Aufbau und es ist nicht ausgeschlossen, dass du einen Fehler findest oder es noch Verbesserungen an den Algorithmen gibt. Schreib mir gerne, falls du',
      'feedback': 'Feedback',
      'imprint': 'Impressum',
      'privacy': 'Datenschutz',
      'welcome_content2': 'hast.',
      'title_step0': 'Art des Turniers',
      'step0_description': 'Möchtest du ein Einzel- oder Doppelturnier spielen? Wähle eine Variante.',
      'single': 'Einzel',
      'double': 'Doppel',
      'title_step1': 'Spieler',
      'step1_description': 'Mit wie vielen Personen möchtest du das Turnier spielen?',
      'number_of_players': 'Anzahl Spieler',
      'title_step2': 'Runden',
      'step2_description': 'Wie viele Runden möchtest du maximal spielen?',
      'number_of_rounds': 'Anzahl Runden',
      'title_step3': 'Tische',
      'step3_description': 'Wie viele Tische kannst du für das Turnier nutzen?',
      'number_of_tables': 'Verfügbare Tische',
      'title_step4': 'Zettel',
      'step4_description': 'Möchtest du Laufzettel generieren oder für jedes Spiel einen Schiedsrichterzettel? Wähle eine Variante.',
      'route_card': 'Laufzettel',
      'draw_option_question': 'Mit {players} Spielern gehen nicht alle in Doppeln auf. Was soll passieren?',
      'draw_option_all_in': 'Alle spielen',
      'draw_option_all_in_1': 'Jede Runde ein Einzel und ein Doppel mit 3 Spielern',
      'draw_option_all_in_2': 'Jede Runde ein Einzel',
      'draw_option_all_in_3': 'Jede Runde ein Doppel mit 3 Spielern',
      'draw_option_byes': 'Nur volle Doppel',
      'draw_option_byes_one': 'Jede Runde hat 1 Spieler ein Freilos',
      'draw_option_byes_more': 'Jede Runde haben {byes} Spieler ein Freilos',
      'distribute_question': '{matches} Spiele pro Runde, aber nur {tables} Tische: Jede Runde wird in {subRounds} Durchgängen gespielt. Wie sollen die Spiele verteilt werden?',
      'distribute_fill_up': 'Alle Tische nutzen',
      'distribute_evenly': 'Gleichmäßig',
      'matches_per_sub_round': 'Spiele pro Durchgang: {matches}',
      'referee_sheet': 'Schiedsrichterzettel',
      'button_next': 'WEITER',
      'button_back': 'ZURÜCK',
      'button_gen': 'GENERIEREN',
      'error_wasm': 'Fehler beim Generieren des PDFs - bitte kontaktiere Marcel Kaufmann.',
      'error_download': 'Fehler beim PDF-Download - bitte kontaktiere Marcel Kaufmann.',
      'error_not': 'Wenn du keine Tisch hast, kannst du kein Turnier spielen.',
      'error_timeout': 'Die Generierung dauert zu lange. Deine Eingaben zur Generierung sind zu komplex, um sie in angemessener Zeit lösen.',
      'plan_loading': 'Der Plan wird ausgelost ...',
      'plan_failed': 'Der Plan konnte nicht ausgelost werden.',
      'plan_perfect': 'Perfekt: Niemand trifft jemanden zweimal.',
      'plan_repeated': '{count} wiederholte Begegnungen.',
      'plan_repeated_one': '1 wiederholte Begegnung.',
      'plan_unavoidable': 'Mindestens {unavoidable} davon sind bei diesen Zahlen nicht vermeidbar.',
      'plan_repeated_players': 'Betroffen sind {players} von {all} Spielern, niemand öfter als {most}-mal.',
      'plan_partners_never': 'Niemand spielt zweimal mit demselben Partner.',
      'plan_partners_repeated': '{count} wiederholte Partnerschaften.',
      'plan_byes_equal': 'Jeder Spieler hat {byes} Pausen.',
      'plan_byes_range': 'Pausen pro Spieler: {fewest} bis {most}.',
      'plan_show': 'Plan anzeigen',
      'plan_round': 'Runde {round}',
      'plan_table': 'Tisch {table}',
      'plan_part': 'Teil {part}',
      'plan_bye': 'Pause',
      'draw_mode_question': 'Wie werden die Spieler zugelost?',
      'draw_mode_cards': 'Mit Spielkarten (Standard)',
      'draw_mode_cards_detail': 'Ihr mischt die Karten und verteilt sie an die Spieler. Jeder findet seinen Plan über seine Karte.',
      'draw_mode_names': 'Mit einer Namensliste',
      'draw_mode_names_detail': 'Die Namen werden wie die Karten zufällig gemischt und stehen auf den Zetteln.',
      'names_label': 'Namen, einer pro Zeile',
      'names_count': '{count} Spieler',
      'names_duplicates': 'Einige Namen stehen mehrfach in der Liste: {names}',
      'names_shuffle': 'Neu auslosen',
      'names_drawn': 'Neu ausgelost: Auslosung Nr. {draw}. Das PDF nutzt diese Auslosung.',
      'names_shuffled': 'Die Reihenfolge der Liste ist egal: Die Namen werden gemischt. Neu auslosen kannst du in der Vorschau im letzten Schritt.',
      'plan_last_sub_round_equal': 'Jeder Spieler spielt {most}-mal im letzten Teil einer Runde.',
      'plan_last_sub_round_range': 'Spiele im letzten Teil einer Runde pro Spieler: {fewest} bis {most}.',
      'plan_csv': 'Plan als CSV herunterladen',
      'csv_header': 'Runde;Teil;Tisch;Seite A;Seite B',
      'csv_separator': ';',
  },
  };

  static List<String> languages() => _localizedValues.keys.toList();

  /// All texts by language and key.
  @visibleForTesting
  static Map<String, Map<String, String>> get values => _localizedValues;

  String get title {
    return _localizedValues[locale.languageCode]!['title']!;
  }

  String get titleStep0 {
    return _localizedValues[locale.languageCode]!['title_step0']!;
  }

  String get titleStep1 {
    return _localizedValues[locale.languageCode]!['title_step1']!;
  }

  String get titleStep2 {
    return _localizedValues[locale.languageCode]!['title_step2']!;
  }

  String get titleStep3 {
    return _localizedValues[locale.languageCode]!['title_step3']!;
  }

  String get titleStep4 {
    return _localizedValues[locale.languageCode]!['title_step4']!;
  }

  String get buttonNext {
    return _localizedValues[locale.languageCode]!['button_next']!;
  }

  String get buttonBack {
    return _localizedValues[locale.languageCode]!['button_back']!;
  }

  String get buttonGen {
    return _localizedValues[locale.languageCode]!['button_gen']!;
  }

  String get step0Description {
    return _localizedValues[locale.languageCode]!['step0_description']!;
  }

  String get single {
    return _localizedValues[locale.languageCode]!['single']!;
  }

  String get double {
    return _localizedValues[locale.languageCode]!['double']!;
  }

  String get step1Description {
    return _localizedValues[locale.languageCode]!['step1_description']!;
  }

  String get step2Description {
    return _localizedValues[locale.languageCode]!['step2_description']!;
  }

  String get step3Description {
    return _localizedValues[locale.languageCode]!['step3_description']!;
  }

  String get numberOfTables {
    return _localizedValues[locale.languageCode]!['number_of_tables']!;
  }

  String get numberOfPlayers {
    return _localizedValues[locale.languageCode]!['number_of_players']!;
  }

  String get numberOfRounds {
    return _localizedValues[locale.languageCode]!['number_of_rounds']!;
  }

  String get step4Description {
    return _localizedValues[locale.languageCode]!['step4_description']!;
  }

  String get routeCard {
    return _localizedValues[locale.languageCode]!['route_card']!;
  }

  String get refereeSheet {
    return _localizedValues[locale.languageCode]!['referee_sheet']!;
  }

  String get errorWasm {
    return _localizedValues[locale.languageCode]!['error_wasm']!;
  }

  String get errorDownload {
    return _localizedValues[locale.languageCode]!['error_download']!;
  }

  String get errorTimeout {
    return _localizedValues[locale.languageCode]!['error_timeout']!;
  }

  String get welcomeTitle {
    return _localizedValues[locale.languageCode]!['welcome_title']!;
  }

  String get welcomeSubtitle {
    return _localizedValues[locale.languageCode]!['welcome_subtitle']!;
  }

  String get welcomeContent1 {
    return _localizedValues[locale.languageCode]!['welcome_content1']!;
  }
  String get welcomeContent2 {
    return _localizedValues[locale.languageCode]!['welcome_content2']!;
  }
  String get feedback {
    return _localizedValues[locale.languageCode]!['feedback']!;
  }
  String get errorNot {
    return _localizedValues[locale.languageCode]!['error_not']!;
  }

  String _value(String key) => _localizedValues[locale.languageCode]![key]!;

  String drawOptionQuestion(int players) => _value('draw_option_question').replaceAll('{players}', '$players');

  String get drawOptionAllIn => _value('draw_option_all_in');

  /// What happens with the remaining players if everybody plays.
  String drawOptionAllInDetail(int remainingPlayers) => _value('draw_option_all_in_$remainingPlayers');

  String get drawOptionByes => _value('draw_option_byes');

  String drawOptionByesDetail(int remainingPlayers) => remainingPlayers == 1
      ? _value('draw_option_byes_one')
      : _value('draw_option_byes_more').replaceAll('{byes}', '$remainingPlayers');

  String distributeQuestion(int matches, int tables, int subRounds) => _value('distribute_question')
      .replaceAll('{matches}', '$matches')
      .replaceAll('{tables}', '$tables')
      .replaceAll('{subRounds}', '$subRounds');

  String get distributeFillUp => _value('distribute_fill_up');

  String get distributeEvenly => _value('distribute_evenly');

  String matchesPerSubRound(List<int> matches) => _value('matches_per_sub_round').replaceAll('{matches}', matches.join(' + '));

  String get planLoading => _value('plan_loading');

  String get planFailed => _value('plan_failed');

  String get planPerfect => _value('plan_perfect');

  String planRepeated(int count) => _value(count == 1 ? 'plan_repeated_one' : 'plan_repeated').replaceAll('{count}', '$count');

  String planUnavoidable(int unavoidable) => _value('plan_unavoidable').replaceAll('{unavoidable}', '$unavoidable');

  String planRepeatedPlayers(int players, int all, int most) => _value('plan_repeated_players')
      .replaceAll('{players}', '$players')
      .replaceAll('{all}', '$all')
      .replaceAll('{most}', '$most');

  String get planPartnersNever => _value('plan_partners_never');

  String planPartnersRepeated(int count) => _value('plan_partners_repeated').replaceAll('{count}', '$count');

  String planByes(int fewest, int most) => fewest == most
      ? _value('plan_byes_equal').replaceAll('{byes}', '$most')
      : _value('plan_byes_range').replaceAll('{fewest}', '$fewest').replaceAll('{most}', '$most');

  String get planShow => _value('plan_show');

  String planRound(int round) => _value('plan_round').replaceAll('{round}', '$round');

  String planTable(int table) => _value('plan_table').replaceAll('{table}', '$table');

  String planPart(int part) => _value('plan_part').replaceAll('{part}', '$part');

  String get planBye => _value('plan_bye');

  String get drawModeQuestion => _value('draw_mode_question');

  String get drawModeCards => _value('draw_mode_cards');

  String get drawModeCardsDetail => _value('draw_mode_cards_detail');

  String get drawModeNames => _value('draw_mode_names');

  String get drawModeNamesDetail => _value('draw_mode_names_detail');

  String get namesLabel => _value('names_label');

  String namesCount(int count) => _value('names_count').replaceAll('{count}', '$count');

  String namesDuplicates(List<String> names) => _value('names_duplicates').replaceAll('{names}', names.join(', '));

  String get namesShuffle => _value('names_shuffle');

  String namesDrawn(int draw) => _value('names_drawn').replaceAll('{draw}', '$draw');

  String get namesShuffled => _value('names_shuffled');

  String planLastSubRound(int fewest, int most) => fewest == most
      ? _value('plan_last_sub_round_equal').replaceAll('{most}', '$most')
      : _value('plan_last_sub_round_range').replaceAll('{fewest}', '$fewest').replaceAll('{most}', '$most');

  String get planCsv => _value('plan_csv');

  String get imprint => _value('imprint');

  String get privacy => _value('privacy');

  String get csvHeader => _value('csv_header');

  String get csvSeparator => _value('csv_separator');
}
