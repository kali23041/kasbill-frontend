import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

const kAppName = 'Friends Laundry';

/// The billing app's light palette (FriendsLaundry lib/theme.dart), so the
/// two apps look like one product: the logo's sky blue, charcoal ink and
/// soft blue-grey surfaces.
abstract final class AppColors {
  /// The blue button and active marks.
  static const primary = Color(0xFF0A76BA);
  static const primaryDark = Color(0xFF0768AA);
  static const primarySoft = Color(0xFFDCEFFB);

  /// The sky blue behind the hanger in the logo.
  static const sky = Color(0xFF0DAAEE);
  static const ink = Color(0xFF1B212C);
  static const body = Color(0xFF5A6675);
  static const faint = Color(0xFF8C97A6);
  static const line = Color(0xFFDDE5EE);

  /// Filled fields and soft chips.
  static const bg = Color(0xFFE9EFF6);

  /// Behind every page.
  static const surface = Color(0xFFF4F6F9);
  static const card = Colors.white;
  static const green = Color(0xFF1B8556);
  static const greenSoft = Color(0xFFD2F0E0);
  static const star = Color(0xFFFFB020);
  static const red = Color(0xFFB93326);
  static const redSoft = Color(0xFFFDE4E1);
  static const orange = Color(0xFFA86200);
  static const amberSoft = Color(0xFFFFEACF);
  static const purple = Color(0xFF2B6CA8);
  static const skySoft = Color(0xFFDDECF9);

  /// Second line of text and see-through buttons on the blue header.
  static const onHeaderSoft = Color(0xD9FFFFFF);
  static const onHeaderFill = Color(0x29FFFFFF);
}

/// Across every page's header, left to right, as in the billing app.
const LinearGradient kBarGradient =
    LinearGradient(colors: [Color(0xFF0768AA), Color(0xFF0768AA)]);

/// The big brand panels: deep blue into the logo's sky blue.
const LinearGradient kHeroGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0768AA), Color(0xFF0768AA)],
);

/// The main button: a touch lighter at the top.
const LinearGradient kButtonGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF0A72B6), Color(0xFF0A72B6)],
);

/// Lift for cards that should stand out, like the live order.
/// Flat look: nothing lifts off the page.
List<BoxShadow> glow(Color c, {double a = .28}) => const [];

/// Barely-there lift for cards on the page.
/// Flat look: cards carry no shadow, only a hairline border.
const List<BoxShadow> kSoftShadow = [];

/// One size scale for the whole app, so every page lines up.
abstract final class Sz {
  /// Page side padding and the gap between groups.
  static const pad = 16.0;
  static const gap = 10.0;

  /// Card and button corners.
  static const radius = 18.0;
  static const radiusSm = 12.0;

  /// Button and field height.
  static const control = 50.0;

  /// Type: page title, card title, section, body, small.
  static const h1 = 24.0;
  static const h2 = 17.0;
  static const h3 = 15.0;
  static const body = 13.5;
  static const small = 12.0;
}

/// Hairline around cards and fields.
const Color kHairline = Color(0xFFE6EAF0);

/// Dark status bar icons, over the light pages.
const SystemUiOverlayStyle kLightOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);

/// Light status bar icons, over the blue header.
const SystemUiOverlayStyle kHeaderOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

/// Body text in Inter; headings (big or heavy) in Outfit, the rounded
/// geometric face that gives the app its Blinkit / Uber feel.
TextStyle txt(double size,
    {FontWeight w = FontWeight.w500,
    Color c = AppColors.ink,
    double? h,
    double ls = 0,
    FontStyle style = FontStyle.normal}) {
  final heading = size >= 17 || (size >= 14.5 && w.value >= 800);
  return heading
      ? display(size, w: w, c: c, h: h, ls: ls, style: style)
      : GoogleFonts.inter(
          fontSize: size,
          fontWeight: w,
          color: c,
          height: h,
          letterSpacing: ls == 0 ? -.1 : ls,
          fontStyle: style);
}

/// Headings, prices and big numbers.
TextStyle display(double size,
        {FontWeight w = FontWeight.w700,
        Color c = AppColors.ink,
        double? h,
        double ls = 0,
        FontStyle style = FontStyle.normal}) =>
    GoogleFonts.outfit(
        fontSize: size,
        fontWeight: w,
        color: c,
        height: h,
        letterSpacing: ls == 0 ? -.3 : ls,
        fontStyle: style);

/// The billing app's light ThemeData.
ThemeData buildTheme() {
  const action = AppColors.primary;
  return ThemeData(
    useMaterial3: true,
    visualDensity: const VisualDensity(horizontal: -1, vertical: -1),
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: GoogleFonts.inter().fontFamily,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    textTheme: GoogleFonts.interTextTheme()
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0A7CC2),
      primary: const Color(0xFF0A7CC2),
      surface: AppColors.surface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      toolbarHeight: 58,
      leadingWidth: 60,
      systemOverlayStyle: kLightOverlay,
      iconTheme: const IconThemeData(color: AppColors.ink),
      actionsIconTheme: const IconThemeData(color: AppColors.ink),
      titleTextStyle: GoogleFonts.inter(
        color: AppColors.ink,
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: action,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(
          color: AppColors.body, fontSize: 13.5, fontWeight: FontWeight.w500),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kHairline)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kHairline)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.3)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.3)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: action,
        foregroundColor: Colors.white,
        disabledBackgroundColor: action.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.3),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: action,
        foregroundColor: Colors.white,
        disabledBackgroundColor: action.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(64, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line, width: 1.4),
        minimumSize: const Size(64, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.card,
      selectedColor: const Color(0xFF252B37),
      checkmarkColor: Colors.white,
      side: const BorderSide(color: AppColors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: WidgetStateColor.resolveWith((s) =>
            s.contains(WidgetState.selected) ? Colors.white : AppColors.ink),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? const Color(0xFF0A7CC2)
              : AppColors.line),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF0A7CC2),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
      ),
    ),
    dividerTheme:
        const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    dialogTheme: DialogThemeData(
      elevation: 0,
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 0,
      modalElevation: 0,
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      constraints: BoxConstraints(maxWidth: 640),
    ),
    snackBarTheme: SnackBarThemeData(
      elevation: 0,
      backgroundColor: const Color(0xFF252B37),
      contentTextStyle: GoogleFonts.inter(
          color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}
