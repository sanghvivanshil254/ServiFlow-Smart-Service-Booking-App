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

  // Dark "Night shift" Deep Teal-Slate tokens
  static const Color nightBg = Color(0xFF0C1416);
  static const Color nightCard = Color(0xFF142226);
  static const Color nightRaised = Color(0xFF192B30);
  static const Color nightPaperText = Color(0xFFF1F7F7);
  static const Color nightHairline = Color(0xFF26424A);
  static const Color nightMuted = Color(0xFF8CA8AE);
  static const Color nightOrange = Color(0xFFFF7A2E);
  static const Color nightHatch = Color(0xFF426D79);

  // Lifted status colours for dark surfaces
  static const Color nightPending = Color(0xFFF59E0B);
  static const Color nightApproved = Color(0xFF34D399);
  static const Color nightCompleted = Color(0xFF38BDF8);
  static const Color nightRejected = Color(0xFFFB7185);

  // Day-shift status colours (also used on cream paper objects)
  static const Color statusPending = Color(0xFFD97706);
  static const Color statusApproved = Color(0xFF1F7A5C);
  static const Color statusCompleted = Color(0xFF2B59C3);
  static const Color statusCancelled = Color(0xFFC8302E);

  // Transitional aliases for screens updated in Stages 3-7
  static const Color primary = orange;
  static const Color accent = orange;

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
  final Color raisedSurface;
  final Color ink;
  final Color orange;
  final Color onOrange;
  final Color orangeTint;
  final Color verifiedGreen;
  final Color stampRed;
  final Color blueprintBlue;
  final Color tapeYellow;
  final Color muted;
  final Color hairline;
  final Color cardBorder;
  final Color hatchLine;
  final Color paperObject;
  final Color onPaperObject;
  final Color onPaperObjectMuted;
  final Color paperObjectBorder;
  final Color paperObjectHairline;
  final Color dispatchHeaderBg;
  final Color dispatchHeaderInk;

  const JobCardColors({
    required this.paper,
    required this.card,
    required this.raisedSurface,
    required this.ink,
    required this.orange,
    required this.onOrange,
    required this.orangeTint,
    required this.verifiedGreen,
    required this.stampRed,
    required this.blueprintBlue,
    required this.tapeYellow,
    required this.muted,
    required this.hairline,
    required this.cardBorder,
    required this.hatchLine,
    required this.paperObject,
    required this.onPaperObject,
    required this.onPaperObjectMuted,
    required this.paperObjectBorder,
    required this.paperObjectHairline,
    required this.dispatchHeaderBg,
    required this.dispatchHeaderInk,
  });

  static const JobCardColors light = JobCardColors(
    paper: AppColors.paper,
    card: AppColors.cardLight,
    raisedSurface: AppColors.cardLight,
    ink: AppColors.ink,
    orange: AppColors.orange,
    onOrange: Colors.white,
    orangeTint: AppColors.orangeTintLight,
    verifiedGreen: AppColors.verifiedGreen,
    stampRed: AppColors.stampRed,
    blueprintBlue: AppColors.blueprintBlue,
    tapeYellow: AppColors.tapeYellow,
    muted: AppColors.mutedLight,
    hairline: AppColors.hairlineLight,
    cardBorder: AppColors.ink,
    hatchLine: AppColors.hairlineLight,
    paperObject: AppColors.cardLight,
    onPaperObject: AppColors.ink,
    onPaperObjectMuted: AppColors.mutedLight,
    paperObjectBorder: AppColors.ink,
    paperObjectHairline: AppColors.hairlineLight,
    dispatchHeaderBg: AppColors.ink,
    dispatchHeaderInk: AppColors.paper,
  );

  static const JobCardColors dark = JobCardColors(
    paper: AppColors.nightBg,
    card: AppColors.nightCard,
    raisedSurface: AppColors.nightRaised,
    ink: AppColors.nightPaperText,
    orange: AppColors.nightOrange,
    onOrange: AppColors.nightBg,
    orangeTint: Color(0x33FF7A2E), // ~20% orange tint
    verifiedGreen: AppColors.nightApproved,
    stampRed: AppColors.nightRejected,
    blueprintBlue: AppColors.nightCompleted,
    tapeYellow: AppColors.tapeYellow,
    muted: AppColors.nightMuted,
    hairline: AppColors.nightHairline,
    cardBorder: AppColors.nightHairline,
    hatchLine: AppColors.nightHatch,
    paperObject: AppColors.nightCard,
    onPaperObject: AppColors.nightPaperText,
    onPaperObjectMuted: AppColors.nightMuted,
    paperObjectBorder: AppColors.nightHairline,
    paperObjectHairline: AppColors.nightHairline,
    dispatchHeaderBg: AppColors.nightBg,
    dispatchHeaderInk: AppColors.nightPaperText,
  );

  /// Status colour for dark/screen surfaces (lifted in Night shift).
  Color statusColor(String status) {
    final isDark = paper == AppColors.nightBg;
    if (!isDark) return AppColors.forStatus(status);
    return switch (status.toLowerCase()) {
      'pending' => AppColors.nightPending,
      'approved' => AppColors.nightApproved,
      'completed' => AppColors.nightCompleted,
      'rejected' || 'cancelled' => AppColors.nightRejected,
      _ => ink,
    };
  }

  /// Status colour on card objects (matches light ink in Day shift, lifted in Night shift).
  Color paperObjectStatusColor(String status) => statusColor(status);

  @override
  JobCardColors copyWith({
    Color? paper,
    Color? card,
    Color? raisedSurface,
    Color? ink,
    Color? orange,
    Color? onOrange,
    Color? orangeTint,
    Color? verifiedGreen,
    Color? stampRed,
    Color? blueprintBlue,
    Color? tapeYellow,
    Color? muted,
    Color? hairline,
    Color? cardBorder,
    Color? hatchLine,
    Color? paperObject,
    Color? onPaperObject,
    Color? onPaperObjectMuted,
    Color? paperObjectBorder,
    Color? paperObjectHairline,
    Color? dispatchHeaderBg,
    Color? dispatchHeaderInk,
  }) {
    return JobCardColors(
      paper: paper ?? this.paper,
      card: card ?? this.card,
      raisedSurface: raisedSurface ?? this.raisedSurface,
      ink: ink ?? this.ink,
      orange: orange ?? this.orange,
      onOrange: onOrange ?? this.onOrange,
      orangeTint: orangeTint ?? this.orangeTint,
      verifiedGreen: verifiedGreen ?? this.verifiedGreen,
      stampRed: stampRed ?? this.stampRed,
      blueprintBlue: blueprintBlue ?? this.blueprintBlue,
      tapeYellow: tapeYellow ?? this.tapeYellow,
      muted: muted ?? this.muted,
      hairline: hairline ?? this.hairline,
      cardBorder: cardBorder ?? this.cardBorder,
      hatchLine: hatchLine ?? this.hatchLine,
      paperObject: paperObject ?? this.paperObject,
      onPaperObject: onPaperObject ?? this.onPaperObject,
      onPaperObjectMuted: onPaperObjectMuted ?? this.onPaperObjectMuted,
      paperObjectBorder: paperObjectBorder ?? this.paperObjectBorder,
      paperObjectHairline: paperObjectHairline ?? this.paperObjectHairline,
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
      raisedSurface: Color.lerp(raisedSurface, other.raisedSurface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      orange: Color.lerp(orange, other.orange, t)!,
      onOrange: Color.lerp(onOrange, other.onOrange, t)!,
      orangeTint: Color.lerp(orangeTint, other.orangeTint, t)!,
      verifiedGreen: Color.lerp(verifiedGreen, other.verifiedGreen, t)!,
      stampRed: Color.lerp(stampRed, other.stampRed, t)!,
      blueprintBlue: Color.lerp(blueprintBlue, other.blueprintBlue, t)!,
      tapeYellow: Color.lerp(tapeYellow, other.tapeYellow, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      hatchLine: Color.lerp(hatchLine, other.hatchLine, t)!,
      paperObject: Color.lerp(paperObject, other.paperObject, t)!,
      onPaperObject: Color.lerp(onPaperObject, other.onPaperObject, t)!,
      onPaperObjectMuted: Color.lerp(onPaperObjectMuted, other.onPaperObjectMuted, t)!,
      paperObjectBorder: Color.lerp(paperObjectBorder, other.paperObjectBorder, t)!,
      paperObjectHairline: Color.lerp(paperObjectHairline, other.paperObjectHairline, t)!,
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
    final groteskFallback = GoogleFonts.bricolageGrotesque(fontWeight: clampedWeight).fontFamily;
    final fallbacks = <String>[
      ...?gujaratiFallback(locale),
      if (groteskFallback != null) groteskFallback,
      'BricolageGrotesque',
    ];
    return GoogleFonts.dmMono(
      fontSize: fontSize,
      fontWeight: clampedWeight,
      color: color ?? jc.ink,
      letterSpacing: letterSpacing,
      decoration: decoration,
    ).copyWith(
      fontFamilyFallback: fallbacks,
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
      onPrimary: tokens.onOrange,
      secondary: tokens.ink,
      onSecondary: tokens.paper,
      surface: tokens.card,
      onSurface: tokens.ink,
      error: tokens.stampRed,
      onError: tokens.onOrange,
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
        prefixIconColor: tokens.muted,
        suffixIconColor: tokens.muted,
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
          foregroundColor: tokens.onOrange,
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
        checkmarkColor: tokens.onOrange,
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: tokens.ink,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: tokens.onOrange,
        ),
        side: BorderSide(color: tokens.hairline, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.raisedSurface,
        indicatorColor: tokens.orange.withValues(alpha: 0.20),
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
        backgroundColor: tokens.raisedSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.cardBorder, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.raisedSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.raisedSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.ink),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.hairline, width: 1.2),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.onOrange;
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
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.orange,
        foregroundColor: tokens.onOrange,
      ),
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
