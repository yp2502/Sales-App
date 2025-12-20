
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Yellow & White Theme
  static const Color primary = Color(0xFFFFC107); // Yellow (Main chip, FAB, Header)
  static const Color primaryDark = Color(0xFFFFA000);
  static const Color primaryLight = Color(0xFFFFD54F); // Used for borders
  static const Color accent = Color(0xFFFFEB3B);
  
  // Backgrounds
  static const Color background = Color(0xFFFFFBE6); // Light cream (Main screen background)
  static const Color surface = Color(0xFFFFFFFF); // White (Dialogs, unselected chips)
  static const Color card = Color(0xFFFFFFFF);
  
  // Text
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color textOnYellow = Color(0xFF000000);
  
  // Others
  static const Color border = Color(0xFFFFD54F); // Light Yellow border for inputs/unselected elements
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF4CAF50);
  
  // Aliases for backward compatibility
  static const Color blue = primary;
  static const Color white = surface;
  static const Color black = textPrimary;
}

// ============================================
// TEXT STYLES - All typography in one place
// ============================================
class AppTextStyles {
  // Font family used everywhere
  static String fontFamily = 'Poppins';
  
  // Headings - ADJUSTED SIZES for normal mobile look
  static TextStyle h1 = GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary); // Was 32
  static TextStyle h2 = GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary); // Was 28
  static TextStyle h3 = GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary); // Was 24 (Now better for list titles)
  static TextStyle h4 = GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary); // Was 20
  
  // Body - Adjusted slightly
  static TextStyle body1 = GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.normal, color: AppColors.textPrimary); // Was 16
  static TextStyle body2 = GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textPrimary); // Standard body size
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
  static const double md = 8.0; // Standard for text inputs/buttons
  static const double lg = 12.0; // Standard for cards/dialogs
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
        titleMedium: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.textPrimary), // Adjusted size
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
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.circular(AppRadius.md)),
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
          shape: RoundedRectangleBorder(borderRadius: AppRadius.circular(AppRadius.md)),
          textStyle: AppTextStyles.button,
        ),
      ),
      
      // Cards - White, subtle rounded corners
      cardTheme: CardTheme(
        color: AppColors.card,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.circular(AppRadius.lg)),
      ),
      
      // Input fields (Dropdowns, TextFields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        
        // Default Border (Light Yellow/PrimaryLight)
        border: OutlineInputBorder(
          borderRadius: AppRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.primaryLight),
        ),
        // Enabled Border
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.primaryLight),
        ),
        // Focused Border (Primary Yellow)
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.circular(AppRadius.md),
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

extension ThemeExtension on BuildContext {
  
  Color get primaryColor => AppColors.primary;
  Color get backgroundColor => AppColors.background;
  Color get surfaceColor => AppColors.surface;
  Color get textColor => AppColors.textPrimary;
  
  TextStyle get h1 => AppTextStyles.h1;
  TextStyle get h2 => AppTextStyles.h2;
  TextStyle get h3 => AppTextStyles.h3;
  TextStyle get body1 => AppTextStyles.body1;
  TextStyle get body2 => AppTextStyles.body2;
  
  double get sm => AppSpacing.sm;
  double get md => AppSpacing.md;
  double get lg => AppSpacing.lg;
}