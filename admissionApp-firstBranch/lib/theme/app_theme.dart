// ============================================
// FILE: lib/theme/app_theme.dart
// ONE FILE TO RULE THEM ALL - Complete Theme System
// ============================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================
// COLORS - All app colors in one place
// ============================================
class AppColors {
  // Yellow & White Theme
  static const Color primary = Color(0xFFFFC107); // Yellow
  static const Color primaryDark = Color(0xFFFFA000);
  static const Color primaryLight = Color(0xFFFFD54F);
  static const Color accent = Color(0xFFFFEB3B);
  
  // Backgrounds
  static const Color background = Color(0xFFFFFBE6); // Light cream
  static const Color surface = Color(0xFFFFFFFF); // White
  static const Color card = Color(0xFFFFFFFF);
  
  // Text
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color textOnYellow = Color(0xFF000000);
  
  // Others
  static const Color border = Color(0xFFFFD54F);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF4CAF50);
  
  // Aliases for backward compatibility (if you used Colors.blue anywhere)
  static const Color blue = primary; // Now blue = yellow!
  static const Color white = surface;
  static const Color black = textPrimary;
}

// ============================================
// TEXT STYLES - All typography in one place
// ============================================
class AppTextStyles {
  // Font family used everywhere
  static String fontFamily = 'Poppins';
  
  // Headings
  static TextStyle h1 = GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  static TextStyle h2 = GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  static TextStyle h3 = GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static TextStyle h4 = GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  
  // Body
  static TextStyle body1 = GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.normal, color: AppColors.textPrimary);
  static TextStyle body2 = GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textPrimary);
  static TextStyle body3 = GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.normal, color: AppColors.textSecondary);
  
  // Special
  static TextStyle button = GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textOnYellow);
  static TextStyle caption = GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.normal, color: AppColors.textSecondary);
  static TextStyle label = GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary);
}

// ============================================
// SPACING - Consistent spacing throughout app
// ============================================
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

// ============================================
// RADIUS - Consistent border radius
// ============================================
class AppRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static BorderRadius circular(double radius) => BorderRadius.circular(radius);
}

// ============================================
// MAIN THEME - Apply to MaterialApp
// ============================================
class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryLight,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.error,
        onPrimary: AppColors.textOnYellow,
        onSecondary: AppColors.textOnYellow,
        onSurface: AppColors.textPrimary,
        onBackground: AppColors.textPrimary,
      ),
      
      // AppBar - Yellow with black text
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnYellow,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textOnYellow),
        iconTheme: IconThemeData(color: AppColors.textOnYellow),
      ),
      
      // Text Theme - Poppins everywhere
      textTheme: TextTheme(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        displaySmall: AppTextStyles.h3,
        headlineMedium: AppTextStyles.h4,
        titleLarge: AppTextStyles.h4,
        titleMedium: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        titleSmall: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        bodyLarge: AppTextStyles.body1,
        bodyMedium: AppTextStyles.body2,
        bodySmall: AppTextStyles.body3,
        labelLarge: AppTextStyles.label,
      ),
      
      // Buttons - Yellow with black text
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnYellow,
          elevation: 2,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: AppTextStyles.button,
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          textStyle: AppTextStyles.button,
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          side: BorderSide(color: AppColors.primary, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: AppTextStyles.button,
        ),
      ),
      
      // Cards - White
      cardTheme: CardTheme(
        color: AppColors.card,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      
      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        labelStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
        hintStyle: GoogleFonts.poppins(color: AppColors.textHint),
      ),
      
      // FAB - Yellow
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnYellow,
      ),
      
      // Icons
      iconTheme: IconThemeData(color: AppColors.textPrimary),
      
      // Divider
      dividerTheme: DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }
}

// ============================================
// THEME EXTENSIONS - Easy access in widgets
// ============================================
extension ThemeExtension on BuildContext {
  // Quick access to colors
  Color get primaryColor => AppColors.primary;
  Color get backgroundColor => AppColors.background;
  Color get surfaceColor => AppColors.surface;
  Color get textColor => AppColors.textPrimary;
  
  // Quick access to text styles
  TextStyle get h1 => AppTextStyles.h1;
  TextStyle get h2 => AppTextStyles.h2;
  TextStyle get h3 => AppTextStyles.h3;
  TextStyle get body1 => AppTextStyles.body1;
  TextStyle get body2 => AppTextStyles.body2;
  
  // Quick access to spacing
  double get sm => AppSpacing.sm;
  double get md => AppSpacing.md;
  double get lg => AppSpacing.lg;
}

// ============================================
// HOW TO USE - COPY THIS SECTION
// ============================================

/* 
STEP 1: Setup in main.dart
----------------------------
import 'theme/app_theme.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'A Tech App',
      theme: AppTheme.theme,  // ONE LINE - APPLIES EVERYWHERE!
      home: HomePage(),
    );
  }
}

STEP 2: Use in any page (3 ways)
---------------------------------

// WAY 1: Just import - colors applied automatically
import 'theme/app_theme.dart';

AppBar(
  // No backgroundColor needed - theme applies yellow automatically!
  title: Text("Title"),  // Font is Poppins automatically!
)

// WAY 2: Use color constants explicitly
import 'theme/app_theme.dart';

Container(
  color: AppColors.primary,  // Yellow
  child: Text("Hello", style: AppTextStyles.h1),
)

// WAY 3: Use context extensions (shortest!)
import 'theme/app_theme.dart';

Container(
  color: context.primaryColor,  // Yellow
  child: Text("Hello", style: context.h1),
)

STEP 3: Remove old hardcoded colors (optional)
-----------------------------------------------
Find any:
  Colors.blue → AppColors.primary (or just remove, theme handles it!)
  backgroundColor: Colors.blue → (remove line)
  TextStyle(...) → AppTextStyles.h1 (or h2, body1, etc.)

BENEFITS:
---------
✅ Change ONE color in app_theme.dart → entire app updates
✅ Consistent fonts everywhere (Poppins)
✅ Consistent spacing and radius
✅ Easy to maintain
✅ Easy to switch themes (just change AppColors values)
*/