import 'package:flutter/painting.dart';

import '../responsive/design_scale.dart';
import 'app_colors.dart';

abstract final class AppFonts {
  static const geist = 'Geist';
  static const satoshi = 'Satoshi';
  static const chillax = 'Chillax';

  static const dial = 'Oswald';
}

abstract final class AppText {
  static TextStyle _style(
    String family,
    double size,
    FontWeight weight, {
    double height = 1.29,
    double letterSpacingPercent = 0,
    Color color = AppColors.black04,
    List<FontVariation>? variations,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size.r,
      fontWeight: weight,
      height: height,
      letterSpacing: size.r * letterSpacingPercent / 100,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
      fontVariations: variations,
    );
  }

  static TextStyle get sectionTitle => _style(
    AppFonts.geist,
    16,
    FontWeight.w600,
    letterSpacingPercent: -2,
    color: AppColors.black04.withValues(alpha: 0.45),
  );

  static TextStyle get pageTitle => _style(
    AppFonts.geist,
    20,
    FontWeight.w600,
    height: 1,
    color: const Color(0xFF000000),
  );

  static TextStyle get navLabel =>
      _style(AppFonts.geist, 12.25, FontWeight.w600, height: 1);

  static TextStyle get greeting => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w400,
    letterSpacingPercent: -2,
    color: AppColors.yellow11,
  );

  static TextStyle get userName => _style(
    AppFonts.geist,
    24,
    FontWeight.w700,
    letterSpacingPercent: -2,
    color: AppColors.light02,
  );

  static TextStyle get traits => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w500,
    letterSpacingPercent: -2,
    color: AppColors.cyanAccent,
  );

  static TextStyle get dialLabel => _style(
    AppFonts.satoshi,
    13,
    FontWeight.w500,
    height: 1,
    color: AppColors.dialInk,
  );

  static TextStyle dialNumber(double size, {required bool active}) => _style(
    AppFonts.dial,
    size,
    active ? FontWeight.w600 : FontWeight.w500,
    height: 1,
    color: AppColors.dialInk,
    variations: [FontVariation.weight(active ? 600 : 500)],
  );

  static TextStyle get cardTitle => _style(
    AppFonts.geist,
    20,
    FontWeight.w700,
    letterSpacingPercent: -2,
    color: AppColors.black10,
  );

  static TextStyle get cardSubtitle => _style(
    AppFonts.satoshi,
    14,
    FontWeight.w400,
    letterSpacingPercent: -2,
    color: AppColors.grey07,
  );

  static TextStyle get outlineButton => _style(
    AppFonts.geist,
    14,
    FontWeight.w600,
    height: 1,
    color: AppColors.white,
  );

  static TextStyle get horoscopeSign =>
      _style(AppFonts.geist, 20, FontWeight.w600, color: AppColors.white);

  static TextStyle get horoscopeDate => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w400,
    color: AppColors.white.withValues(alpha: 0.43),
  );

  static TextStyle get horoscopeBody => _style(
    AppFonts.satoshi,
    14,
    FontWeight.w400,
    height: 19 / 14,
    letterSpacingPercent: -2,
    color: AppColors.white,
  );

  static TextStyle get readMore => _style(
    AppFonts.satoshi,
    13,
    FontWeight.w500,
    height: 1,
    color: AppColors.readMore,
  );

  static TextStyle luckyNumberLabel({required bool large}) => _style(
    AppFonts.satoshi,
    large ? 16 : 12,
    FontWeight.w500,
    height: 1.29,
    color: large ? AppColors.tealDeep : AppColors.tealNumerology,
  );

  static TextStyle get luckyNumberValue => _style(
    AppFonts.chillax,
    42,
    FontWeight.w500,
    height: 1,
    color: AppColors.white,
  );

  static TextStyle get guidanceTitle => _style(
    AppFonts.satoshi,
    14,
    FontWeight.w700,
    color: AppColors.primaryDarkest,
  );

  static TextStyle guidanceBody(
    Color color, {
    FontWeight weight = FontWeight.w400,
  }) => _style(AppFonts.satoshi, 14, weight, height: 19 / 14, color: color);

  static TextStyle get journalTitle => _style(
    AppFonts.geist,
    24,
    FontWeight.w600,
    letterSpacingPercent: -2,
    color: AppColors.ink3,
  );

  static TextStyle get journalSubtitle =>
      _style(AppFonts.satoshi, 16, FontWeight.w400, color: AppColors.charcoal);

  static TextStyle monthChip({required bool selected}) => _style(
    AppFonts.satoshi,
    16,
    FontWeight.w500,
    height: 1,
    color: selected ? AppColors.white : const Color(0xFF000000),
  );

  static TextStyle get recentEntries => _style(
    AppFonts.geist,
    20,
    FontWeight.w600,
    letterSpacingPercent: -2,
    color: AppColors.black04,
  );

  static TextStyle get addEntry => _style(
    AppFonts.satoshi,
    14,
    FontWeight.w500,
    height: 1.4,
    letterSpacingPercent: -1,
    color: AppColors.tealLink,
  );

  static TextStyle get entryDay => _style(
    AppFonts.satoshi,
    32,
    FontWeight.w500,
    height: 1,
    color: AppColors.teal,
  );

  static TextStyle get entryMonth => _style(
    AppFonts.satoshi,
    20,
    FontWeight.w700,
    height: 1,
    letterSpacingPercent: -2,
    color: const Color(0xFF000000),
  );

  static TextStyle get entryWeekday => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w400,
    height: 1,
    color: AppColors.body,
  );

  static TextStyle get entryTitle => _style(
    AppFonts.satoshi,
    16,
    FontWeight.w700,
    height: 1,
    color: const Color(0xFF000000),
  );

  static TextStyle get entryBody => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w400,
    height: 16 / 12,
    color: AppColors.body,
  );

  static TextStyle get entryTime => _style(
    AppFonts.satoshi,
    10,
    FontWeight.w400,
    height: 1,
    color: AppColors.body,
  );

  static TextStyle get periodSelected => _style(
    AppFonts.chillax,
    14,
    FontWeight.w500,
    height: 1,
    color: AppColors.primary,
  );

  static TextStyle get periodUnselected => _style(
    AppFonts.geist,
    14,
    FontWeight.w400,
    height: 1,
    color: AppColors.primaryDark.withValues(alpha: 0.6),
  );

  static TextStyle get profileName =>
      _style(AppFonts.geist, 16, FontWeight.w500, color: AppColors.ink2);

  static TextStyle get profileMeta => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w400,
    color: AppColors.ink2.withValues(alpha: 0.6),
  );

  static TextStyle get signName => _style(
    AppFonts.geist,
    14,
    FontWeight.w400,
    color: AppColors.primaryDarkest,
  );

  static TextStyle get signCaption =>
      _style(AppFonts.satoshi, 12, FontWeight.w400, color: AppColors.grey07);

  static TextStyle get selectedSign => _style(
    AppFonts.geist,
    14,
    FontWeight.w500,
    color: const Color(0xFF000000),
  );

  static TextStyle get focusLabel =>
      _style(AppFonts.satoshi, 16, FontWeight.w400, color: AppColors.muted);

  static TextStyle get focusValue =>
      _style(AppFonts.satoshi, 15, FontWeight.w700, color: AppColors.tealDeep);

  static TextStyle get insightCardTitle =>
      _style(AppFonts.satoshi, 16, FontWeight.w700, color: AppColors.ink);

  static TextStyle get insightCardBody => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w500,
    height: 22 / 12,
    color: AppColors.body,
  );

  static TextStyle get luckTitle =>
      _style(AppFonts.satoshi, 14, FontWeight.w700, color: AppColors.ink);

  static TextStyle get luckValue => _style(
    AppFonts.satoshi,
    14,
    FontWeight.w700,
    height: 1,
    color: AppColors.tealMuted,
  );

  static TextStyle get funFactsTitle =>
      _style(AppFonts.satoshi, 16, FontWeight.w500, color: AppColors.white);

  static TextStyle get funFactsBody => _style(
    AppFonts.satoshi,
    12,
    FontWeight.w500,
    height: 22 / 12,
    color: AppColors.light02,
  );

  static TextStyle get destinyNumber => _style(
    AppFonts.chillax,
    40,
    FontWeight.w500,
    height: 1,
    color: const Color(0xFF7F7961),
  );

  static TextStyle get destinyTitle => _style(
    AppFonts.satoshi,
    16,
    FontWeight.w700,
    color: const Color(0xFF000000),
  );

  static TextStyle get destinySubtitle => _style(
    AppFonts.satoshi,
    14,
    FontWeight.w500,
    color: AppColors.tealSeeker,
  );
}
