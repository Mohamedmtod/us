import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// App locale provider defaulting to Arabic RTL (`Locale('ar')`).
final localeProvider = StateProvider<Locale>((ref) => const Locale('ar'));
