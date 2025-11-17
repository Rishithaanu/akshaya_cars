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

      // typography (keeps your previous choice)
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

  /// Background wrapper that provides the full-screen decorative dark gradient.
  ///
  /// Responsive behaviour:
  /// - On narrow devices (phones) the child fills available width (no gutters).
  /// - On wide devices (tablets / web) the child is centered with a max width to avoid stretching.
  static Widget backgroundScaffold({required Widget child}) {
    return SizedBox.expand(
      child: Stack(
        children: [
          // Decorative full-screen dark gradient (same as your admin screen)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0B1020),
                    Color(0xFF1A0B2E),
                    Color(0xFF0F1C3A),
                    Color(0xFF0D1B2A),
                  ],
                  stops: [0.0, 0.4, 0.7, 1.0],
                ),
              ),
            ),
          ),

          // Responsive content placement
          SafeArea(
            child: LayoutBuilder(builder: (context, constraints) {
              // If the available width is large, constrain child to a max width and center it.
              // If width is small (phones), just use full width so there's no side gutter.
              const double maxCenteredWidth = 960; // for very large screens you might pick something bigger
              const double centerThreshold = 700; // when to switch to centered layout

              if (constraints.maxWidth >= centerThreshold) {
                // Centered + max width for large screens (keeps UI readable)
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxCenteredWidth),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                      child: child,
                    ),
                  ),
                );
              } else {
                // For phones: fill horizontally (no extra side gutters)
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  child: child,
                );
              }
            }),
          ),
        ],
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
