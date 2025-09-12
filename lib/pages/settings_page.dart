import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.homeSettings)),
      body: ListView(
        children: const [
          ListTile(title: Text('Idioma: pt-PT')), // placeholder
        ],
      ),
    );
  }
}


