import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../app/locale_provider.dart';
import '../../../../app/notification_provider.dart';
import '../../../../app/theme.dart';
import '../../../../l10n/app_localizations.dart';
import 'profile_section.dart';

class PreferencesSection extends ConsumerWidget {
  const PreferencesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final notificationsEnabled = ref.watch(notificationsProvider);

    final themeModeLabel = switch (themeMode) {
      ThemeMode.system => l10n.systemMode,
      ThemeMode.light => l10n.lightMode,
      ThemeMode.dark => l10n.darkMode,
    };

    final localeLabel = switch (locale.languageCode) {
      'fr' => l10n.french,
      'en' => l10n.english,
      'de' => l10n.german,
      'it' => l10n.italian,
      _ => l10n.french,
    };

    return ProfileSection(
      title: l10n.profilePreferences,
      icon: LucideIcons.settings,
      children: [
        ProfileSectionTile(
          icon: LucideIcons.sun,
          label: l10n.theme,
          value: themeModeLabel,
          onTap: () => _showThemePicker(context, ref, themeMode),
        ),
        ProfileSectionTile(
          icon: LucideIcons.globe,
          label: l10n.language,
          value: localeLabel,
          onTap: () => _showLanguagePicker(context, ref, locale),
        ),
        ProfileSectionTile(
          icon: LucideIcons.bell,
          label: l10n.notifications,
          trailing: Switch.adaptive(
            value: notificationsEnabled,
            onChanged: (_) => ref.read(notificationsProvider.notifier).toggle(),
            activeTrackColor: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  void _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.theme,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _ThemeOption(
                icon: LucideIcons.smartphone,
                label: l10n.systemMode,
                selected: current == ThemeMode.system,
                onTap: () {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
              _ThemeOption(
                icon: LucideIcons.sun,
                label: l10n.lightMode,
                selected: current == ThemeMode.light,
                onTap: () {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              _ThemeOption(
                icon: LucideIcons.moon,
                label: l10n.darkMode,
                selected: current == ThemeMode.dark,
                onTap: () {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    Locale current,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final languages = [
      (const Locale('fr'), l10n.french, '🇫🇷'),
      (const Locale('en'), l10n.english, '🇬🇧'),
      (const Locale('de'), l10n.german, '🇩🇪'),
      (const Locale('it'), l10n.italian, '🇮🇹'),
    ];

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.language,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...languages.map(
                (lang) => _ThemeOption(
                  label: '${lang.$3}  ${lang.$2}',
                  selected: current.languageCode == lang.$1.languageCode,
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale(lang.$1);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: icon != null
          ? Icon(
              icon,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            )
          : null,
      title: Text(
        label,
        style: TextStyle(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: selected
          ? Icon(LucideIcons.check, color: theme.colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }
}
