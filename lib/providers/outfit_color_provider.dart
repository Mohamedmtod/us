import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_model.dart';
import '../features/characters/data/outfit_recolor_service.dart';
import 'auth_provider.dart';
import 'couple_provider.dart';
import 'widget_payload_provider.dart';

/// Exposes resolved [OutfitColorSet] for the current user & partner.
final myOutfitColorsProvider = Provider<OutfitColorSet>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  return OutfitColorSet.fromProfile(profile);
});

final partnerOutfitColorsProvider = Provider<OutfitColorSet>((ref) {
  final profile = ref.watch(partnerProfileProvider).valueOrNull;
  return OutfitColorSet.fromProfile(profile);
});

/// Updates the active user's garment hex colors cleanly on `profiles` and
/// triggers widget sync.
final outfitColorControllerProvider = Provider<OutfitColorController>((ref) {
  return OutfitColorController(ref);
});

class OutfitColorController {
  OutfitColorController(this._ref);

  final Ref _ref;

  Future<void> saveColors({
    required UserProfile profile,
    String? primaryHex,
    bool clearPrimary = false,
    String? secondaryHex,
    bool clearSecondary = false,
    String? tertiaryHex,
    bool clearTertiary = false,
  }) async {
    final updated = profile.copyWith(
      outfitColorHex: primaryHex,
      clearOutfitColor: clearPrimary,
      outfitSecondaryHex: secondaryHex,
      clearOutfitSecondary: clearSecondary,
      outfitTertiaryHex: tertiaryHex,
      clearOutfitTertiary: clearTertiary,
    );
    await _ref.read(profileRepositoryProvider).upsertProfile(updated);
    _ref.invalidate(currentProfileProvider);
    final payload = _ref.read(widgetPayloadProvider);
    await _ref.read(homeWidgetServiceProvider).syncPayload(payload);
  }
}
