import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingDraft {
  const OnboardingDraft({
    this.displayName = '',
    this.birthDate,
  });

  final String displayName;
  final DateTime? birthDate;

  OnboardingDraft copyWith({
    String? displayName,
    DateTime? birthDate,
    bool clearBirthDate = false,
  }) {
    return OnboardingDraft(
      displayName: displayName ?? this.displayName,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    );
  }
}

final onboardingDraftProvider = StateProvider<OnboardingDraft>(
  (ref) => const OnboardingDraft(),
);
