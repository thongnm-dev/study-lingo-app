import 'package:flutter/material.dart';

import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      _LegalPage(title: AppLocalizations.of(context).settingsTermsOfService);
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) =>
      _LegalPage(title: AppLocalizations.of(context).settingsPrivacyPolicy);
}

/// Says that the text is still to come. Put it here once it is approved.
class _LegalPage extends StatelessWidget {
  const _LegalPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: PageBody(
      children: [
        Text(
          AppLocalizations.of(context).legalPending,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    ),
  );
}
