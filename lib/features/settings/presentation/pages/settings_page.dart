import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_event.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
      ),
      backgroundColor: theme.colorScheme.background,
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppDimensions.p8),
            children: [
              // --- Theme Mode Setting ---
              _buildSectionHeader(context, l10n.theme),
              Card(
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.r12),
                ),
                // --- FIX: Replaced SegmentedButton with a Column of styled tiles ---
                child: Column(
                  children: [
                    _ThemeTile(
                      title: l10n.lightMode,
                      value: ThemeMode.light,
                      groupValue: state.themeMode,
                      onChanged: (value) {
                        _showConfirmationDialog(
                          context: context,
                          title: l10n.changeTheme,
                          content: l10n.changeThemeConfirmation,
                          onConfirm: () {
                            context
                                .read<SettingsBloc>()
                                .add(ThemeChanged(value));
                          },
                        );
                      },
                    ),
                    _ThemeTile(
                      title: l10n.darkMode,
                      value: ThemeMode.dark,
                      groupValue: state.themeMode,
                      onChanged: (value) {
                        _showConfirmationDialog(
                          context: context,
                          title: l10n.changeTheme,
                          content: l10n.changeThemeConfirmation,
                          onConfirm: () {
                            context
                                .read<SettingsBloc>()
                                .add(ThemeChanged(value));
                          },
                        );
                      },
                    ),
                    _ThemeTile(
                      title: l10n.systemDefault,
                      value: ThemeMode.system,
                      groupValue: state.themeMode,
                      hasBorder: false, // No border for the last item
                      onChanged: (value) {
                        _showConfirmationDialog(
                          context: context,
                          title: l10n.changeTheme,
                          content: l10n.changeThemeConfirmation,
                          onConfirm: () {
                            context
                                .read<SettingsBloc>()
                                .add(ThemeChanged(value));
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.p32),

              // --- Language Setting ---
              _buildSectionHeader(context, l10n.language),
              Card(
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.r12),
                ),
                child: Column(
                  children: [
                    _LanguageTile(
                      languageName: 'English',
                      locale: const Locale('en'),
                      currentLocale: state.locale,
                    ),
                    _LanguageTile(
                      languageName: '中文',
                      locale: const Locale('zh'),
                      currentLocale: state.locale,
                    ),
                    _LanguageTile(
                      languageName: 'ភាសាខ្មែរ',
                      locale: const Locale('km'),
                      currentLocale: state.locale,
                      hasBorder: false,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.p8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onConfirm();
            },
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}

/// A helper widget for a styled language selection tile.
class _LanguageTile extends StatelessWidget {
  final String languageName;
  final Locale locale;
  final Locale currentLocale;
  final bool hasBorder;

  const _LanguageTile({
    required this.languageName,
    required this.locale,
    required this.currentLocale,
    this.hasBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final bool isSelected = currentLocale.languageCode == locale.languageCode;

    return InkWell(
      onTap: () {
        if (isSelected) return; // Don't show dialog if already selected
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.changeLanguage),
            content: Text(l10n.changeLanguageConfirmation),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.read<SettingsBloc>().add(LanguageChanged(locale));
                },
                child: Text(l10n.ok),
              ),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.p16, vertical: AppDimensions.p8),
        decoration: BoxDecoration(
          border: hasBorder
              ? Border(bottom: BorderSide(color: theme.dividerColor, width: 0.5))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(languageName, style: theme.textTheme.bodyLarge),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}

/// A helper widget for a styled theme selection tile.
class _ThemeTile extends StatelessWidget {
  final String title;
  final ThemeMode value;
  final ThemeMode groupValue;
  final Function(ThemeMode) onChanged;
  final bool hasBorder;

  const _ThemeTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.hasBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isSelected = value == groupValue;

    return InkWell(
      onTap: () {
        if (isSelected) return; // Don't show dialog if already selected
        onChanged(value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.p8, vertical: AppDimensions.p8),
        decoration: BoxDecoration(
          border: hasBorder
              ? Border(bottom: BorderSide(color: theme.dividerColor, width: 0.5))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: theme.textTheme.bodyLarge),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
