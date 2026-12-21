import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

// Kabadiya colours: green, white and black.
// (The names stay the same as before, so every screen picks up the new look.)
class AppColors {
  static const Color green900 = Color(0xFF10231A); // ink: titles and dark cards (website dark green-black)
  static const Color green700 = Color(0xFF2F6B1F); // main green (website)
  static const Color green600 = Color(0xFF4E9A2A);
  static const Color green100 = Color(0xFFE6F6C4);
  static const Color green50 = Color(0xFFF4FBE3);
  static const Color lime = Color(0xFFC9F36B); // lime highlight (website)
  static const Color limeDark = Color(0xFF7CC52B);
  static const Color accent = Color(0xFFF2B544);
  static const Color accent600 = Color(0xFFC27C0E);
  static const Color red = Color(0xFFC62E2E);
  static const Color red100 = Color(0xFFFDE8E6);
  static const Color blue = Color(0xFF1C6FB8);
  static const Color blue100 = Color(0xFFE2F0FB);
  static const Color yellow100 = Color(0xFFFFF3D6);
  static const Color yellow700 = Color(0xFF8A5A00);
  static const Color muted = Color(0xFF6B7470);
  static const Color border = Color(0xFFE3E8DC);
  static const Color background = Color(0xFFF5F7F1);

  // dark surfaces (tutorial, nav bar, black cards)
  static const Color ink = Color(0xFF10231A);
  static const Color ink2 = Color(0xFF213329);
  static const Color ink3 = Color(0xFF33473C);

  // lime gradient of the website hero (light top, deeper green bottom)
  static const LinearGradient limeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD4F77C), Color(0xFF8ED33A)],
  );
}

// Round dark back button (top left of every inner screen).
class _RoundBackIcon extends StatelessWidget {
  final IconData icon;
  const _RoundBackIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF26392E), Color(0xFF10231A)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true);
  final text = base.textTheme.apply(bodyColor: AppColors.green900, displayColor: AppColors.green900);
  final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(40));
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green700,
      primary: AppColors.green700,
      secondary: AppColors.lime,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    // the back arrow and the menu button are round and dark everywhere
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const _RoundBackIcon(Icons.arrow_back_ios_new_rounded),
      closeButtonIconBuilder: (_) => const _RoundBackIcon(Icons.close_rounded),
      drawerButtonIconBuilder: (_) => const _RoundBackIcon(Icons.menu_rounded),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.green900,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      centerTitle: false,
      leadingWidth: 64,
      toolbarHeight: 64,
      titleSpacing: 8,
      titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.green900, letterSpacing: -0.4),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      prefixIconColor: AppColors.muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.green900, width: 1.6),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green900,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.border,
        elevation: 0,
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: pill,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.green900,
        minimumSize: const Size(64, 54),
        shape: pill,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.green900,
        backgroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        side: const BorderSide(color: AppColors.border, width: 1.4),
        shape: pill,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.green700,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    // flat design: no shadows anywhere
    shadowColor: Colors.transparent,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      backgroundColor: AppColors.green900,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.lime,
      side: const BorderSide(color: AppColors.border),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.green900),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.muted,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      indicator: BoxDecoration(color: AppColors.green900, borderRadius: BorderRadius.circular(30)),
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.green900,
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
    dialogTheme: DialogThemeData(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.green900),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 0,
      modalElevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: SnackBarThemeData(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentTextStyle: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
    ),
    drawerTheme: const DrawerThemeData(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(28))),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.green900 : null),
    ),
    popupMenuTheme: PopupMenuThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AppColors.border)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.green700),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
