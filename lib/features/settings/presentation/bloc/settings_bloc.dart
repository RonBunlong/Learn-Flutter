
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_event.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_state.dart';

class SettingsBloc extends HydratedBloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<ThemeChanged>(_onThemeChanged);
    on<LanguageChanged>(_onLanguageChanged);
  }

  void _onThemeChanged(ThemeChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(themeMode: event.themeMode));
  }

  void _onLanguageChanged(LanguageChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(locale: event.locale));
  }

  @override
  SettingsState? fromJson(Map<String, dynamic> json) {
    try {
      final themeMode = ThemeMode.values.firstWhere(
        (e) => e.toString() == json['themeMode'],
        orElse: () => ThemeMode.system,
      );
      final locale = Locale(json['languageCode'] as String);
      return SettingsState(themeMode: themeMode, locale: locale);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(SettingsState state) {
    return {
      'themeMode': state.themeMode.toString(),
      'languageCode': state.locale.languageCode,
    };
  }
}