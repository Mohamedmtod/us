import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/outfit_palette.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/outfit_color_provider.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../data/outfit_recolor_service.dart';
import 'character_renderer.dart';

Future<void> showOutfitColorSheet(
  BuildContext context, {
  required UserProfile profile,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.starry.sheetSurface,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => OutfitColorSheet(profile: profile),
  );
}

class OutfitColorSheet extends ConsumerStatefulWidget {
  const OutfitColorSheet({super.key, required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<OutfitColorSheet> createState() => _OutfitColorSheetState();
}

class _OutfitColorSheetState extends ConsumerState<OutfitColorSheet> {
  late GarmentPiece _selectedPiece;
  late String? _primaryHex;
  late String? _secondaryHex;
  late String? _tertiaryHex;
  late final TextEditingController _hexController;

  // Explicit HSL state keeps Hue stable even when Saturation -> 0 or Lightness -> extremes.
  late double _hue;
  late double _saturation;
  late double _lightness;

  String? _error;
  bool _isSaving = false;
  VoidCallback? _cancelHaptic;

  @override
  void initState() {
    super.initState();
    _selectedPiece = GarmentPiece.forAvatar(widget.profile.avatarType).first;
    _primaryHex = widget.profile.outfitColorHex;
    _secondaryHex = widget.profile.outfitSecondaryHex;
    _tertiaryHex = widget.profile.outfitTertiaryHex;
    _hexController = TextEditingController(
      text: _activeHexFor(_selectedPiece) ?? '',
    );
    _syncHslFromPiece(_selectedPiece);
  }

  @override
  void dispose() {
    _cancelHaptic?.call();
    _hexController.dispose();
    super.dispose();
  }

  String? _activeHexFor(GarmentPiece piece) {
    switch (piece) {
      case GarmentPiece.boyHoodie:
      case GarmentPiece.girlHijab:
        return _primaryHex;
      case GarmentPiece.boyPants:
      case GarmentPiece.girlTop:
        return _secondaryHex;
      case GarmentPiece.girlSkirt:
        return _tertiaryHex;
    }
  }

  void _syncHslFromPiece(GarmentPiece piece) {
    final color = OutfitPalette.parseColor(_activeHexFor(piece)) ??
        OutfitPalette.defaultColorForPiece(piece);
    final hsl = HSLColor.fromColor(color);
    _hue = hsl.hue;
    _saturation = hsl.saturation;
    _lightness = hsl.lightness.clamp(0.08, 0.95);
  }

  void _setPieceHex(
    GarmentPiece piece,
    String? hex, {
    bool updateText = true,
    bool syncHsl = true,
  }) {
    setState(() {
      _error = null;
      switch (piece) {
        case GarmentPiece.boyHoodie:
        case GarmentPiece.girlHijab:
          _primaryHex = hex;
        case GarmentPiece.boyPants:
        case GarmentPiece.girlTop:
          _secondaryHex = hex;
        case GarmentPiece.girlSkirt:
          _tertiaryHex = hex;
      }
      if (updateText) {
        _hexController.text = hex ?? '';
      }
      if (syncHsl) {
        _syncHslFromPiece(piece);
      }
    });
  }

  void _applyHslChange({
    double? hue,
    double? saturation,
    double? lightness,
  }) {
    final nextHue = (hue ?? _hue).clamp(0.0, 360.0);
    var nextSat = (saturation ?? _saturation).clamp(0.0, 1.0);
    var nextLight = (lightness ?? _lightness).clamp(0.08, 0.95);

    // Dragging Hue on an achromatic piece (e.g. default gray pants #A6A9B6)
    // lifts saturation so the selected hue is immediately visible.
    if (hue != null && nextSat < 0.20) {
      nextSat = 0.55;
      if (nextLight < 0.20 || nextLight > 0.85) {
        nextLight = 0.50;
      }
    }

    final color = HSLColor.fromAHSL(1.0, nextHue, nextSat, nextLight).toColor();
    final hex = OutfitPalette.toHex(color);
    setState(() {
      _hue = nextHue;
      _saturation = nextSat;
      _lightness = nextLight;
      _error = null;
      switch (_selectedPiece) {
        case GarmentPiece.boyHoodie:
        case GarmentPiece.girlHijab:
          _primaryHex = hex;
        case GarmentPiece.boyPants:
        case GarmentPiece.girlTop:
          _secondaryHex = hex;
        case GarmentPiece.girlSkirt:
          _tertiaryHex = hex;
      }
      _hexController.text = hex;
    });
  }

  OutfitColorSet get _previewColors => OutfitColorSet(
        primary: OutfitPalette.parseColor(_primaryHex),
        secondary: OutfitPalette.parseColor(_secondaryHex),
        tertiary: OutfitPalette.parseColor(_tertiaryHex),
      );

  Color get _activeDisplayColor =>
      OutfitPalette.parseColor(_activeHexFor(_selectedPiece)) ??
      OutfitPalette.defaultColorForPiece(_selectedPiece);

  String _pieceLabel(AppLocalizations l10n, GarmentPiece piece) {
    switch (piece) {
      case GarmentPiece.boyHoodie:
        return l10n.outfitPieceBoyHoodie;
      case GarmentPiece.boyPants:
        return l10n.outfitPieceBoyPants;
      case GarmentPiece.girlHijab:
        return l10n.outfitPieceGirlHijab;
      case GarmentPiece.girlTop:
        return l10n.outfitPieceGirlTop;
      case GarmentPiece.girlSkirt:
        return l10n.outfitPieceGirlSkirt;
    }
  }

  Future<void> _save() async {
    final typed = _hexController.text.trim();
    if (typed.isNotEmpty) {
      final normalized = normalizeHexColor(typed);
      if (normalized == null) {
        setState(() => _error = AppLocalizations.of(context)!.outfitInvalidHex);
        return;
      }
      _setPieceHex(_selectedPiece, normalized, updateText: false);
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref.read(outfitColorControllerProvider).saveColors(
            profile: widget.profile,
            primaryHex: _primaryHex,
            clearPrimary: _primaryHex == null,
            secondaryHex: _secondaryHex,
            clearSecondary: _secondaryHex == null,
            tertiaryHex: _tertiaryHex,
            clearTertiary: _tertiaryHex == null,
          );
      _cancelHaptic?.call();
      _cancelHaptic = AppHaptics.confirm();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = localizedErrorMessage(AppLocalizations.of(context)!, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    final pieces = GarmentPiece.forAvatar(widget.profile.avatarType);
    final activeColor = _activeDisplayColor;
    final activeHex = _activeHexFor(_selectedPiece) ??
        OutfitPalette.toHex(OutfitPalette.defaultColorForPiece(_selectedPiece));

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.outfitColorsTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Center(
              child: CharacterRenderer(
                avatarType: widget.profile.avatarType,
                activity: ActivityId.relaxing,
                mood: MoodId.happy,
                size: 132,
                animate: false,
                outfitColors: _previewColors,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: pieces.map((piece) {
                final selected = piece == _selectedPiece;
                return ChoiceChip(
                  label: Text(_pieceLabel(l10n, piece)),
                  selected: selected,
                  onSelected: (_) {
                    AppHaptics.tap();
                    setState(() {
                      _selectedPiece = piece;
                      _hexController.text = _activeHexFor(piece) ?? '';
                      _syncHslFromPiece(piece);
                      _error = null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: OutfitPalette.curatedPresets.map((preset) {
                final isSelected = _activeHexFor(_selectedPiece) == preset.hex;
                return Semantics(
                  label: preset.label,
                  selected: isSelected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    onTap: () {
                      AppHaptics.tap();
                      _setPieceHex(_selectedPiece, preset.hex);
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: preset.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? tokens.textPrimary
                              : tokens.controlBorder,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: isSelected
                          ? Icon(
                              AppIcons.check,
                              color:
                                  OutfitPalette.checkmarkColorFor(preset.color),
                              size: 20,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.glassSurface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: tokens.glassBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: activeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: tokens.controlBorder),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      activeHex,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: tokens.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _GradientColorSlider(
              key: const ValueKey('outfit_hue_slider'),
              label: l10n.outfitSliderHue,
              value: _hue.clamp(0.0, 360.0),
              min: 0.0,
              max: 360.0,
              gradientColors: OutfitPalette.hueGradientColors,
              thumbColor: HSLColor.fromAHSL(1.0, _hue, 0.85, 0.55).toColor(),
              ringColor: Theme.of(context).brightness == Brightness.dark
                  ? tokens.textPrimary
                  : tokens.sheetSurface,
              shadowColor: tokens.textPrimary,
              borderColor: tokens.controlBorder,
              labelColor: tokens.textSecondary,
              onChanged: (h) {
                AppHaptics.sliderTick();
                _applyHslChange(hue: h);
              },
            ),
            const SizedBox(height: 12),
            _GradientColorSlider(
              key: const ValueKey('outfit_saturation_slider'),
              label: l10n.outfitSliderSaturation,
              value: _saturation.clamp(0.0, 1.0),
              min: 0.0,
              max: 1.0,
              gradientColors: [
                HSLColor.fromAHSL(1.0, _hue, 0.0, _lightness).toColor(),
                HSLColor.fromAHSL(1.0, _hue, 0.5, _lightness).toColor(),
                HSLColor.fromAHSL(1.0, _hue, 1.0, _lightness).toColor(),
              ],
              thumbColor: activeColor,
              ringColor: Theme.of(context).brightness == Brightness.dark
                  ? tokens.textPrimary
                  : tokens.sheetSurface,
              shadowColor: tokens.textPrimary,
              borderColor: tokens.controlBorder,
              labelColor: tokens.textSecondary,
              onChanged: (s) {
                AppHaptics.sliderTick();
                _applyHslChange(saturation: s);
              },
            ),
            const SizedBox(height: 12),
            _GradientColorSlider(
              key: const ValueKey('outfit_lightness_slider'),
              label: l10n.outfitSliderLightness,
              value: _lightness.clamp(0.08, 0.95),
              min: 0.08,
              max: 0.95,
              gradientColors: [
                HSLColor.fromAHSL(1.0, _hue, _saturation, 0.08).toColor(),
                HSLColor.fromAHSL(1.0, _hue, _saturation, 0.52).toColor(),
                HSLColor.fromAHSL(1.0, _hue, _saturation, 0.95).toColor(),
              ],
              thumbColor: activeColor,
              ringColor: Theme.of(context).brightness == Brightness.dark
                  ? tokens.textPrimary
                  : tokens.sheetSurface,
              shadowColor: tokens.textPrimary,
              borderColor: tokens.controlBorder,
              labelColor: tokens.textSecondary,
              onChanged: (l) {
                AppHaptics.sliderTick();
                _applyHslChange(lightness: l);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hexController,
              maxLength: 7,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: l10n.outfitCustomHexLabel,
                hintText: l10n.outfitHexHint,
                counterText: '',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: tokens.controlBorder, width: 1.5),
                    ),
                  ),
                ),
              ),
              onChanged: (val) {
                final norm = normalizeHexColor(val);
                if (norm != null) {
                  _setPieceHex(_selectedPiece, norm, updateText: false);
                }
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              InlineErrorBanner(message: _error!),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () {
                            AppHaptics.softImpact();
                            _setPieceHex(_selectedPiece, null);
                          },
                    child: Text(
                      l10n.outfitResetShort,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Integrated 28px gradient bar with an overlaid RTL/LTR-aligned [Slider].
class _GradientColorSlider extends StatelessWidget {
  const _GradientColorSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.gradientColors,
    required this.thumbColor,
    required this.ringColor,
    required this.shadowColor,
    required this.borderColor,
    required this.labelColor,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final List<Color> gradientColors;
  final Color thumbColor;
  final Color ringColor;
  final Color shadowColor;
  final Color borderColor;
  final Color labelColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 28,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: borderColor),
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: gradientColors,
                  ),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 28,
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  overlayColor: thumbColor.withValues(alpha: 0.18),
                  thumbShape: _ColorRingThumbShape(
                    fillColor: thumbColor,
                    ringColor: ringColor,
                    shadowColor: shadowColor,
                  ),
                  trackShape: const RectangularSliderTrackShape(),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorRingThumbShape extends SliderComponentShape {
  const _ColorRingThumbShape({
    required this.fillColor,
    required this.ringColor,
    required this.shadowColor,
  });

  final Color fillColor;
  final Color ringColor;
  final Color shadowColor;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(13);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(
      center + const Offset(0, 1),
      13,
      Paint()
        ..color = shadowColor.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawCircle(center, 13, Paint()..color = ringColor);
    canvas.drawCircle(center, 10, Paint()..color = fillColor);
  }
}
