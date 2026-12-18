import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Light "Day shift" tokens
  static const Color paper = Color(0xFFF5EFE4);
  static const Color cardLight = Color(0xFFFFFBF2);
  static const Color ink = Color(0xFF1B1F3B);
  static const Color orange = Color(0xFFFF6B1A);
  static const Color verifiedGreen = Color(0xFF1F7A5C);
  static const Color stampRed = Color(0xFFC8302E);
  static const Color blueprintBlue = Color(0xFF2B59C3);
  static const Color tapeYellow = Color(0xFFF4C430);
  static const Color mutedLight = Color(0xFF6B6A75);
  static const Color hairlineLight = Color(0xFFD9CDB8);
  static const Color orangeTintLight = Color(0xFFFFD9C2);

  // Transitional aliases for screens updated in Stages 3-7
  static const Color primary = orange;
  static const Color accent = orange;

  // Dark "Night shift" tokens
  static const Color nightBg = Color(0xFF14172B);
  static const Color nightCard = Color(0xFF1E2240);
  static const Color nightPaperText = Color(0xFFF5EFE4);
  static const Color nightHairline = Color(0xFF343A66);
  static const Color nightGreen = Color(0xFF32A87F);
  static const Color nightRed = Color(0xFFE85654);
  static const Color nightBlue = Color(0xFF5C89F2);
  static const Color nightYellow = Color(0xFFF8D056);
  static const Color nightMuted = Color(0xFFA7AAC0);
  static const Color nightOrangeTint = Color(0xFF3E2621);
  static const Color nightHeader = Color(0xFF0E1021);

  // Status colours
  static const Color statusPending = Color(0xFFD97706);
  static const Color statusApproved = Color(0xFF1F7A5C);
  static const Color statusCompleted = Color(0xFF2B59C3);
  static const Color statusCancelled = Color(0xFFC8302E);

  static Color forStatus(String status) {
    return switch (status.toLowerCase()) {
      'pending' => statusPending,
      'approved' => statusApproved,
      'completed' => statusCompleted,
      'rejected' || 'cancelled' => statusCancelled,
      _ => ink,
    };
  }
}

@immutable
class JobCardColors extends ThemeExtension<JobCardColors> {
  final Color paper;
  final Color card;
  final Color ink;
  final Color orange;
  final Color orangeTint;
  final Color verifiedGreen;
  final Color stampRed;
  final Color blueprintBlue;
  final Color tapeYellow;
  final Color muted;
  final Color hairline;
  final Color cardBorder;
  final Color dispatchHeaderBg;
  final Color dispatchHeaderInk;

  const JobCardColors({
    required this.paper,
    required this.card,
    required this.ink,
    required this.orange,
    required this.orangeTint,
    required this.verifiedGreen,
    required this.stampRed,
    required this.blueprintBlue,
    required this.tapeYellow,
    required this.muted,
    required this.hairline,
    required this.cardBorder,
    required this.dispatchHeaderBg,
    required this.dispatchHeaderInk,
  });

  static const JobCardColors light = JobCardColors(
    paper: AppColors.paper,
    card: AppColors.cardLight,
    ink: AppColors.ink,
    orange: AppColors.orange,
    orangeTint: AppColors.orangeTintLight,
    verifiedGreen: AppColors.verifiedGreen,
    stampRed: AppColors.stampRed,
    blueprintBlue: AppColors.blueprintBlue,
    tapeYellow: AppColors.tapeYellow,
    muted: AppColors.mutedLight,
    hairline: AppColors.hairlineLight,
    cardBorder: AppColors.ink,
    dispatchHeaderBg: AppColors.ink,
    dispatchHeaderInk: AppColors.paper,
  );

  static const JobCardColors dark = JobCardColors(
    paper: AppColors.nightBg,
    card: AppColors.nightCard,
    ink: AppColors.nightPaperText,
    orange: AppColors.orange,
    orangeTint: AppColors.nightOrangeTint,
    verifiedGreen: AppColors.nightGreen,
    stampRed: AppColors.nightRed,
    blueprintBlue: AppColors.nightBlue,
    tapeYellow: AppColors.nightYellow,
    muted: AppColors.nightMuted,
    hairline: AppColors.nightHairline,
    cardBorder: AppColors.nightHairline,
    dispatchHeaderBg: AppColors.nightHeader,
    dispatchHeaderInk: AppColors.nightPaperText,
  );

  Color statusColor(String status) {
    return switch (status.toLowerCase()) {
      'pending' => AppColors.statusPending,
      'approved' => verifiedGreen,
      'completed' => blueprintBlue,
      'rejected' || 'cancelled' => stampRed,
      _ => ink,
    };
  }

  @override
  JobCardColors copyWith({
    Color? paper,
    Color? card,
    Color? ink,
    Color? orange,
    Color? orangeTint,
    Color? verifiedGreen,
    Color? stampRed,
    Color? blueprintBlue,
    Color? tapeYellow,
    Color? muted,
    Color? hairline,
    Color? cardBorder,
    Color? dispatchHeaderBg,
    Color? dispatchHeaderInk,
  }) {
    return JobCardColors(
      paper: paper ?? this.paper,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      orange: orange ?? this.orange,
      orangeTint: orangeTint ?? this.orangeTint,
      verifiedGreen: verifiedGreen ?? this.verifiedGreen,
      stampRed: stampRed ?? this.stampRed,
      blueprintBlue: blueprintBlue ?? this.blueprintBlue,
      tapeYellow: tapeYellow ?? this.tapeYellow,
      muted: muted ?? this.muted,
      hairline: hairline ?? this.hairline,
      cardBorder: cardBorder ?? this.cardBorder,
      dispatchHeaderBg: dispatchHeaderBg ?? this.dispatchHeaderBg,
      dispatchHeaderInk: dispatchHeaderInk ?? this.dispatchHeaderInk,
    );
  }

  @override
  JobCardColors lerp(ThemeExtension<JobCardColors>? other, double t) {
    if (other is! JobCardColors) return this;
    return JobCardColors(
      paper: Color.lerp(paper, other.paper, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      orange: Color.lerp(orange, other.orange, t)!,
      orangeTint: Color.lerp(orangeTint, other.orangeTint, t)!,
      verifiedGreen: Color.lerp(verifiedGreen, other.verifiedGreen, t)!,
      stampRed: Color.lerp(stampRed, other.stampRed, t)!,
      blueprintBlue: Color.lerp(blueprintBlue, other.blueprintBlue, t)!,
      tapeYellow: Color.lerp(tapeYellow, other.tapeYellow, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      dispatchHeaderBg: Color.lerp(dispatchHeaderBg, other.dispatchHeaderBg, t)!,
      dispatchHeaderInk: Color.lerp(dispatchHeaderInk, other.dispatchHeaderInk, t)!,
    );
  }
}

class AppTheme {
  static ThemeData light({Locale? locale}) => _build(Brightness.light, locale: locale);
  static ThemeData dark({Locale? locale}) => _build(Brightness.dark, locale: locale);

  static List<String>? gujaratiFallback(Locale? locale) {
    if (locale?.languageCode != 'gu') return null;
    final w400 = GoogleFonts.notoSansGujarati(fontWeight: FontWeight.w400).fontFamily;
    final w500 = GoogleFonts.notoSansGujarati(fontWeight: FontWeight.w500).fontFamily;
    final w600 = GoogleFonts.notoSansGujarati(fontWeight: FontWeight.w600).fontFamily;
    final w700 = GoogleFonts.notoSansGujarati(fontWeight: FontWeight.w700).fontFamily;
    return <String>[
      if (w400 != null) w400,
      if (w500 != null) w500,
      if (w600 != null) w600,
      if (w700 != null) w700,
      'NotoSansGujarati',
    ];
  }

  static TextStyle mono(
    BuildContext context, {
    double? fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.5,
    TextDecoration? decoration,
  }) {
    final jc = context.jobColors;
    final locale = Localizations.maybeLocaleOf(context);
    final isGu = locale?.languageCode == 'gu';
    final clampedWeight =
        fontWeight.value >= FontWeight.w500.value ? FontWeight.w500 : FontWeight.w400;
    return GoogleFonts.dmMono(
      fontSize: fontSize,
      fontWeight: clampedWeight,
      color: color ?? jc.ink,
      letterSpacing: letterSpacing,
      decoration: decoration,
    ).copyWith(
      fontFamilyFallback: gujaratiFallback(locale),
      height: isGu ? 1.35 : null,
    );
  }

  static TextTheme _applyFallback(
    TextTheme theme,
    List<String>? fallback, {
    bool isGujarati = false,
  }) {
    if (fallback == null && !isGujarati) return theme;
    TextStyle? adjust(TextStyle? s) {
      if (s == null) return null;
      return s.copyWith(
        fontFamilyFallback: fallback ?? s.fontFamilyFallback,
        height: isGujarati ? (s.height != null && s.height! > 1.35 ? s.height : 1.35) : s.height,
      );
    }

    return theme.copyWith(
      displayLarge: adjust(theme.displayLarge),
      displayMedium: adjust(theme.displayMedium),
      displaySmall: adjust(theme.displaySmall),
      headlineLarge: adjust(theme.headlineLarge),
      headlineMedium: adjust(theme.headlineMedium),
      headlineSmall: adjust(theme.headlineSmall),
      titleLarge: adjust(theme.titleLarge),
      titleMedium: adjust(theme.titleMedium),
      titleSmall: adjust(theme.titleSmall),
      bodyLarge: adjust(theme.bodyLarge),
      bodyMedium: adjust(theme.bodyMedium),
      bodySmall: adjust(theme.bodySmall),
      labelLarge: adjust(theme.labelLarge),
      labelMedium: adjust(theme.labelMedium),
      labelSmall: adjust(theme.labelSmall),
    );
  }

  static ThemeData _build(Brightness brightness, {Locale? locale}) {
    final isDark = brightness == Brightness.dark;
    final isGu = locale?.languageCode == 'gu';
    final tokens = isDark ? JobCardColors.dark : JobCardColors.light;
    final fallback = gujaratiFallback(locale);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: tokens.orange,
      brightness: brightness,
      primary: tokens.orange,
      onPrimary: Colors.white,
      secondary: tokens.ink,
      onSecondary: isDark ? AppColors.nightBg : AppColors.paper,
      surface: tokens.card,
      onSurface: tokens.ink,
      error: tokens.stampRed,
      onError: Colors.white,
      outline: tokens.cardBorder,
      outlineVariant: tokens.hairline,
    );

    final baseTextTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
    ).textTheme;
    final grotesk = GoogleFonts.bricolageGrotesqueTextTheme(baseTextTheme).apply(
      bodyColor: tokens.ink,
      displayColor: tokens.ink,
    );
    final textTheme = _applyFallback(grotesk, fallback, isGujarati: isGu);
    final pillShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(22));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.paper,
      textTheme: textTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.paper,
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: (textTheme.titleLarge ?? const TextStyle()).copyWith(
          fontSize: 22,
          height: isGu ? 1.35 : 1.25,
          fontWeight: FontWeight.w700,
          color: tokens.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: tokens.cardBorder, width: 1.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.card,
        hintStyle: TextStyle(color: tokens.muted),
        labelStyle: TextStyle(color: tokens.muted, fontWeight: FontWeight.w500),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.cardBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.cardBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.orange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.stampRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.stampRed, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.orange,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: pillShape,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.ink,
          foregroundColor: tokens.paper,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: pillShape,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.ink,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: tokens.cardBorder, width: 1.5),
          shape: pillShape,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.orange,
          minimumSize: const Size(48, 48),
          shape: pillShape,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.card,
        selectedColor: tokens.orange,
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: tokens.ink,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        side: BorderSide(color: tokens.hairline, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.paper,
        indicatorColor: tokens.orangeTint,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? tokens.orange : tokens.muted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontSize: 12,
            height: isGu ? 1.38 : 1.25,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.ink : tokens.muted,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.ink,
        unselectedLabelColor: tokens.muted,
        indicatorColor: tokens.orange,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: tokens.hairline,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.cardBorder, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.paper),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return tokens.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.verifiedGreen;
          return tokens.hairline;
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: tokens.card,
          selectedBackgroundColor: tokens.orangeTint,
          selectedForegroundColor: tokens.ink,
          foregroundColor: tokens.muted,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: isGu ? 1.35 : 1.2,
          ),
          side: BorderSide(color: tokens.cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.hairline, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.orange,
        linearTrackColor: tokens.hairline,
      ),
    );
  }
}

extension JobCardThemeX on BuildContext {
  JobCardColors get jobColors => Theme.of(this).extension<JobCardColors>() ?? JobCardColors.light;
}
