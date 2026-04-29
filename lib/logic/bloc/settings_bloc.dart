import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
/// Base class for all settings-related events.
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Toggles between Light and Dark mode.
class ToggleTheme extends SettingsEvent {}

/// Toggles whether the virtual keyboard is allowed to pop up.
class ToggleKeyboard extends SettingsEvent {}

/// Toggles the horizontal scroll lock in the WebView.
class ToggleScrollLock extends SettingsEvent {}

// State
/// Represents the current configuration of the application.
class SettingsState extends Equatable {
  /// The current theme (light/dark/system).
  final ThemeMode themeMode;
  
  /// Whether the WebView allows the OS keyboard to be displayed.
  final bool isKeyboardEnabled;
  
  /// Whether the WebView prevents horizontal scrolling.
  final bool isScrollLocked;

  const SettingsState({
    required this.themeMode,
    required this.isKeyboardEnabled,
    required this.isScrollLocked,
  });

  factory SettingsState.initial() {
    return const SettingsState(
      themeMode: ThemeMode.light,
      isKeyboardEnabled: false,
      isScrollLocked: false,
    );
  }

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? isKeyboardEnabled,
    bool? isScrollLocked,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      isKeyboardEnabled: isKeyboardEnabled ?? this.isKeyboardEnabled,
      isScrollLocked: isScrollLocked ?? this.isScrollLocked,
    );
  }

  @override
  List<Object?> get props => [themeMode, isKeyboardEnabled, isScrollLocked];
}

// Bloc
/// Manages global application settings and state.
/// This Bloc handles theme switching and WebView-specific UX toggles
/// like keyboard restrictions and scroll locking.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(SettingsState.initial()) {
    on<ToggleTheme>((event, emit) {
      final newThemeMode = state.themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
      emit(state.copyWith(themeMode: newThemeMode));
    });

    on<ToggleKeyboard>((event, emit) {
      emit(state.copyWith(isKeyboardEnabled: !state.isKeyboardEnabled));
    });

    on<ToggleScrollLock>((event, emit) {
      emit(state.copyWith(isScrollLocked: !state.isScrollLocked));
    });
  }
}
