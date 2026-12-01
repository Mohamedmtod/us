import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// App-level Starry Twilight appearance selection. Dark remains the default.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
