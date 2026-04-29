import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class ToggleTheme extends SettingsEvent {}

class ToggleKeyboard extends SettingsEvent {}

class ToggleScrollLock extends SettingsEvent {}

// State
class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final bool isKeyboardEnabled;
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
