import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/AppConstants.dart';
import 'package:tournament_cards_website/AppLocalizations.dart';
import 'package:tournament_cards_website/ui/TTTheme.dart';
import 'package:url_launcher/url_launcher.dart';

/// Page hero of the TT-Hub design system (tt-hero): tag, title, lead.
class HeroSectionWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = TTColors.of(context);
    final texts = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 560;
    final lead = TextStyle(fontSize: 18, height: 1.55, color: c.muted);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.bg,
        gradient: RadialGradient(
          center: Alignment(0.7, -1.6),
          radius: 1.6,
          colors: [c.accentSoft, c.bg],
          stops: [0.0, 0.7],
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, narrow ? 32 : 48, 20, narrow ? 24 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: TTTheme.maxTool),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(999)),
                child: Text('Match Generator', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.accent)),
              ),
              SizedBox(height: 12),
              Text(
                texts.welcomeSubtitle,
                style: TextStyle(fontSize: narrow ? 28 : 40, fontWeight: FontWeight.w700, height: 1.12, letterSpacing: -0.6, color: c.ink),
              ),
              SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 640),
                child: Text.rich(
                  TextSpan(
                    style: lead,
                    children: [
                      TextSpan(text: texts.welcomeContent1),
                      TextSpan(
                        text: ' ${texts.feedback} ',
                        style: TextStyle(color: c.accent, fontWeight: FontWeight.w600),
                        recognizer: TapGestureRecognizer()..onTap = () => launchUrl(AppConstants.mailtoURI),
                      ),
                      TextSpan(text: texts.welcomeContent2),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
