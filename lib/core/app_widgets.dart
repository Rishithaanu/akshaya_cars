// lib/core/app_widgets.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'package:google_fonts/google_fonts.dart'; // ensure google_fonts in pubspec.yaml

class AppWidgets {
  static ThemeData theme() {
    final base = ThemeData.light();
    return base.copyWith(
      // keep scaffold background transparent; the outer background container supplies the gradient
      scaffoldBackgroundColor: Colors.transparent,

      // typography
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(bodyColor: Colors.black87),

      // app bar
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.black87),
        iconTheme: IconThemeData(color: Colors.black87),
      ),

      // card surface color (use stable property)
      cardColor: AppColors.card,

      // floating action button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: AppColors.primary),

      // switch
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) => AppColors.primary),
        trackColor: MaterialStateProperty.all(AppColors.primary.withOpacity(0.35)),
      ),

      // chip theme
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary.withOpacity(0.12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        secondaryLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  // call this in the top-level widget (wrap MaterialApp with this gradient Container if you want)
  static Widget backgroundScaffold({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.bgTop, AppColors.bgBottom], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
      child: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.bgTop,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), offset: const Offset(0, 18), blurRadius: 50),
                BoxShadow(color: Colors.white.withOpacity(0.6), offset: const Offset(-10, -10), blurRadius: 24),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  static Widget logo(double size) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.directions_car, size: size * 0.7, color: AppColors.primary),
        const SizedBox(height: 6),
        Text('AKSHAYA CARS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: size * 0.18, letterSpacing: 1.2, color: Colors.black87)),
      ],
    );
  }
}
