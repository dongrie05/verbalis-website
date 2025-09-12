import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/l10n/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final settingsController = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primaryContainer.withValues(alpha: 0.3),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header com botão de voltar e título
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/'),
                      icon: Icon(
                        Icons.arrow_back,
                        color: colorScheme.onSurface,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: colorScheme.surface.withValues(alpha: 0.8),
                        shape: const CircleBorder(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          t.settings,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Espaço para centralizar
                  ],
                ),
              ),

              // Container principal com as configurações
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Música
                      _SettingsSlider(
                        icon: Icons.music_note,
                        title: t.music,
                        value: settings.musicVolume,
                        onChanged: (value) => settingsController.setMusicVolume(value),
                        enabled: settings.musicEnabled,
                        onToggle: (enabled) => settingsController.setMusicEnabled(enabled),
                      ),
                      
                      const Divider(height: 24),
                      
                      // Som
                      _SettingsSlider(
                        icon: Icons.volume_up,
                        title: t.sound,
                        value: settings.soundVolume,
                        onChanged: (value) => settingsController.setSoundVolume(value),
                        enabled: settings.soundEnabled,
                        onToggle: (enabled) => settingsController.setSoundEnabled(enabled),
                      ),
                      
                      const Divider(height: 24),
                      
                      // Alterar Aparência
                      _SettingsTile(
                        icon: Icons.palette,
                        title: t.changeAppearance,
                        onTap: () {
                          // TODO: Implementar mudança de aparência
                        },
                      ),
                      
                      const Divider(height: 24),
                      
                      // Estilo de Texto
                      _SettingsTile(
                        icon: Icons.text_fields,
                        title: t.textStyle,
                        onTap: () {
                          // TODO: Implementar estilo de texto
                        },
                      ),
                      
                      const Divider(height: 24),
                      
                      // Idioma
                      _LanguageTile(
                        icon: Icons.language,
                        title: t.language,
                        currentLocale: settings.currentLocale,
                        onLocaleChanged: (locale) => settingsController.setLocale(locale),
                      ),
                      
                      const Divider(height: 24),
                      
                      // Acerca de
                      _SettingsTile(
                        icon: Icons.info_outline,
                        title: t.about,
                        onTap: () {
                          // TODO: Implementar página acerca de
                        },
                      ),
                      
                      const Spacer(),
                      
                      // Mensagem de feedback
                      Text(
                        t.feedbackMessage,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Botão Contactar-nos
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            // TODO: Implementar contacto
                          },
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: Text(t.contactUs),
                          style: FilledButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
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

class _SettingsSlider extends StatelessWidget {
  final IconData icon;
  final String title;
  final double value;
  final ValueChanged<double> onChanged;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const _SettingsSlider({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          color: colorScheme.onPrimaryContainer,
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: value,
                  onChanged: enabled ? onChanged : null,
                  activeColor: colorScheme.primary,
                  inactiveColor: colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onToggle,
                activeColor: colorScheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: colorScheme.onPrimaryContainer,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: colorScheme.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;

  const _LanguageTile({
    required this.icon,
    required this.title,
    required this.currentLocale,
    required this.onLocaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: () => _showLanguageDialog(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: colorScheme.onPrimaryContainer,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              currentLocale.languageCode == 'pt' ? 'Português' : 'English',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: colorScheme.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Português'),
              leading: Radio<Locale>(
                value: const Locale('pt', 'PT'),
                groupValue: currentLocale,
                onChanged: (value) {
                  if (value != null) {
                    onLocaleChanged(value);
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
            ListTile(
              title: const Text('English'),
              leading: Radio<Locale>(
                value: const Locale('en', 'US'),
                groupValue: currentLocale,
                onChanged: (value) {
                  if (value != null) {
                    onLocaleChanged(value);
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


