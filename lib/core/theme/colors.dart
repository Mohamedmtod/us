import 'package:flutter/material.dart';

/// Starry Twilight color palette locked in `docs/CONTRACTS.md` section 12,
/// with high-contrast semantic tokens for >=4.5:1 text accessibility.
class AppColors {
  AppColors._();

  static const Color primaryLavender = Color(0xFF9681D9);
  static const Color lightLavenderText = Color(0xFFD7CBFB); // >= 8:1 on dark
  static const Color deepTwilightPurple = Color(0xFF463181);
  static const Color midnightNavy = Color(0xFF082674);
  static const Color royalBlue = Color(0xFF3365CA);
  static const Color calmTeal = Color(0xFF2C7B91);
  static const Color deepPineTeal = Color(0xFF0F4456);

  // Dark mode (default)
  static const Color darkText = Color(0xFFF5F3FF);
  static const Color darkMutedText = Color(0xFFD5D1EC); // >= 7:1 on dark surface
  static const Color darkSurface = Color(0xFF10355F);
  static const Color darkSheetNavy = Color(0xFF102854);
  static const Color darkGlassStrong = Color(0xFF143163);
  static const Color darkErrorBg = Color(0xFF4A1D2C);
  static const Color darkErrorText = Color(0xFFFFD6DD);

  // Modern Twilight preset (optional sleek obsidian-indigo, ADR-ENV-22)
  static const Color twilightObsidianTop = Color(0xFF061338);
  static const Color twilightIndigoBottom = Color(0xFF0D1B44);
  static const Color twilightGlassSurface = Color(0xFF13214E);
  static const Color twilightSheetSurface = Color(0xFF152456);
  static const Color twilightAccent = Color(0xFFA794F0);
  static const Color twilightAccentText = Color(0xFFE2D9FF);

  // Semantic can_call availability colors
  static const Color canCallDark = Color(0xFF4DD0A1);
  static const Color canCallLight = Color(0xFF147A58);

  // Light mode
  static const Color lightBackground = Color(0xFFF6F4FC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1B1438);
  static const Color lightMutedText = Color(0xFF4A4268);
  static const Color lightBorder = Color(0xFFD6CFF2);

  // Velvet Rose preset (dark candlelit plum + silk rose, ADR-ENV-26)
  static const Color velvetPlumTop = Color(0xFF1D0E1B);
  static const Color velvetWineBottom = Color(0xFF32152A);
  static const Color velvetGlassSurface = Color(0xFF3A1B32);
  static const Color velvetGlassStrong = Color(0xFF44203B);
  static const Color velvetSheetSurface = Color(0xFF271223);
  static const Color velvetAccent = Color(0xFFE8A0B8);
  static const Color velvetAccentText = Color(0xFFF5C6D6);
  static const Color velvetText = Color(0xFFFFF5F8);
  static const Color velvetMutedText = Color(0xFFE5C7D3);
  static const Color velvetDnd = Color(0xFFFF7A59); // Δh ~32° from rose accent
  static const Color velvetErrorBg = Color(0xFF521622);
  static const Color velvetErrorText = Color(0xFFFFD8DE);

  // Warm Ivory preset (editorial cream linen + deep rose-burgundy, ADR-ENV-26)
  static const Color ivoryTop = Color(0xFFFAF4EE);
  static const Color ivoryBottom = Color(0xFFF1E3D8);
  static const Color ivoryCard = Color(0xFFFFFDFB);
  static const Color ivoryBorder = Color(0xFFE2CFC4);
  static const Color ivoryAccent = Color(0xFF8C3B55);
  static const Color ivoryAccentText = Color(0xFF7A2F48);
  static const Color ivoryText = Color(0xFF24161A);
  static const Color ivoryMutedText = Color(0xFF5F4A50);
  static const Color ivoryDnd = Color(0xFFC93B2B); // Δh >= 25° from burgundy accent

  // Sage Morning preset (botanical sage daylight, ADR-ENV-26)
  static const Color sageTop = Color(0xFFDEE9D8);
  static const Color sageBottom = Color(0xFFCFDDC6);
  static const Color sageCard = Color(0xFFF7FBF3);
  static const Color sageBorder = Color(0xFFBDD0B4);
  static const Color sageAccent = Color(0xFF3F6B4A);
  static const Color sageAccentText = Color(0xFF2E5438);
  static const Color sageText = Color(0xFF152419);
  static const Color sageMutedText = Color(0xFF3F5445);
  static const Color sageAvailable = Color(0xFF1F6E8C); // Δh >= 25° from sage
  static const Color sageCanCall = Color(0xFF136F78); // Δh >= 25° from sage
  static const Color sageDnd = Color(0xFFB33245);

  // Royal Navy preset (deep midnight navy + champagne gold, ADR-ENV-27)
  static const Color royalNavyTop = Color(0xFF07142E);
  static const Color royalNavyBottom = Color(0xFF0F254E);
  static const Color royalGlassSurface = Color(0xFF142D5C);
  static const Color royalGlassStrong = Color(0xFF183569);
  static const Color royalSheetSurface = Color(0xFF0D2044);
  static const Color royalAccent = Color(0xFFE8C47C);
  static const Color royalAccentText = Color(0xFFF5DFA8);
  static const Color royalText = Color(0xFFF5F7FF);
  static const Color royalMutedText = Color(0xFFD0D9F2);
  static const Color royalDnd = Color(0xFFF28B9F); // Δh ~52° from gold accent

  // Ocean Night preset (sapphire navy + soft sky-blue glow, ADR-ENV-27)
  static const Color oceanTop = Color(0xFF071B36);
  static const Color oceanBottom = Color(0xFF0C2E56);
  static const Color oceanGlassSurface = Color(0xFF113763);
  static const Color oceanGlassStrong = Color(0xFF154173);
  static const Color oceanSheetSurface = Color(0xFF0B2547);
  static const Color oceanAccent = Color(0xFF7CC6FE);
  static const Color oceanAccentText = Color(0xFFB3E0FF);
  static const Color oceanText = Color(0xFFF0F8FF);
  static const Color oceanMutedText = Color(0xFFC8E0F4);
  static const Color oceanDnd = Color(0xFFF28B9F); // Δh ~142° from sky accent

  // Midnight Mocha preset (roasted espresso + honey caramel, ADR-ENV-27)
  static const Color mochaTop = Color(0xFF1B1310);
  static const Color mochaBottom = Color(0xFF2C1E18);
  static const Color mochaGlassSurface = Color(0xFF36251E);
  static const Color mochaGlassStrong = Color(0xFF402C24);
  static const Color mochaSheetSurface = Color(0xFF241914);
  static const Color mochaAccent = Color(0xFFE6B07B);
  static const Color mochaAccentText = Color(0xFFF7D6B2);
  static const Color mochaText = Color(0xFFFFF7F0);
  static const Color mochaMutedText = Color(0xFFE5D2C5);
  static const Color mochaDnd = Color(0xFFF27D94); // Δh ~42° from caramel accent
  static const Color mochaErrorBg = Color(0xFF521A24);
  static const Color mochaErrorText = Color(0xFFFFD8DE);

  // Azure Breeze preset (airy sky daylight + classic navy ink, ADR-ENV-27)
  static const Color azureTop = Color(0xFFEAF3FC);
  static const Color azureBottom = Color(0xFFD9E8F8);
  static const Color azureCard = Color(0xFFFAFCFF);
  static const Color azureBorder = Color(0xFFC2D7F0);
  static const Color azureAccent = Color(0xFF133C7A);
  static const Color azureAccentText = Color(0xFF103368);
  static const Color azureText = Color(0xFF0E1F3D);
  static const Color azureMutedText = Color(0xFF3A4F73);
  static const Color azureDnd = Color(0xFFB33245); // Δh ~135° from navy accent

  // Peach Glow preset (sunlit peach + warm terracotta, ADR-ENV-27)
  static const Color peachTop = Color(0xFFFDF1EA);
  static const Color peachBottom = Color(0xFFF7DFD2);
  static const Color peachCard = Color(0xFFFFFBF8);
  static const Color peachBorder = Color(0xFFEBCBC0);
  static const Color peachAccent = Color(0xFF9E3B2C);
  static const Color peachAccentText = Color(0xFF873023);
  static const Color peachText = Color(0xFF291714);
  static const Color peachMutedText = Color(0xFF634843);
  static const Color peachDnd = Color(0xFFB01E5B); // Δh ~33° from terracotta
}
