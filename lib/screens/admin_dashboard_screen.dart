// lib/screens/admin_dashboard_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_widgets.dart';
import '../common/custom_button.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.email?.toLowerCase() != 'admin@gmail.com') {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return const Scaffold(body: SizedBox.shrink());
    }

    return AppWidgets.backgroundScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        extendBody: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.indigo.shade900.withOpacity(0.95),
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.cyanAccent),
            onPressed: () => Navigator.pop(context),
          ),
          title: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.cyan, Colors.purpleAccent],
            ).createShader(bounds),
            child: const Text(
              'ADMIN PANEL',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 7,
                fontSize: 21,
                color: Colors.white,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.cyanAccent),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ],
        ),
        body: Container(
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
          child: SafeArea(
            child: LayoutBuilder(builder: (context, outerConstraints) {
              // compute adaptive horizontal padding — slightly larger on big screens
              final double horizontalPadding = outerConstraints.maxWidth > 720 ? 36 : 20;

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontalPadding, 16, horizontalPadding, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroStats(),
                    const SizedBox(height: 28),
                    LayoutBuilder(builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 760;
                      return isWide
                          ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: _FinancialAndActions()),
                          const SizedBox(width: 20),
                          Expanded(flex: 4, child: _RecentActivityCard()),
                        ],
                      )
                          : Column(
                        children: [
                          _FinancialAndActions(),
                          const SizedBox(height: 24),
                          _RecentActivityCard(),
                        ],
                      );
                    }),
                    const SizedBox(height: 36),
                    _QuickActionsRow(),
                    const SizedBox(height: 44),
                    // use relative height that's safe across devices
                    // centered row with responsive button width
                    LayoutBuilder(builder: (context, constraints) {
                      // choose a sensible max width for the button so it doesn't stretch too wide on tablets
                      final double maxButtonWidth = 520;
                      final double buttonWidth = constraints.maxWidth > maxButtonWidth ? maxButtonWidth : constraints.maxWidth;

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: buttonWidth,
                            height: 78,
                            child: _PremiumButton(
                              label: 'OPEN FINANCIAL OVERVIEW',
                              onPressed: () => Navigator.pushNamed(context, '/financial'),
                            ),
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: 40),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VEHICLES OVERVIEW',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 3.5,
            shadows: [Shadow(color: Colors.cyanAccent, blurRadius: 18)],
          ),
        ),
        const SizedBox(height: 20),

        // responsive grid: aspect calculated from available width
        // LayoutBuilder -> compute childAspectRatio from available width
        LayoutBuilder(builder: (context, constraints) {
          // available width inside the column (after padding)
          final double totalWidth = constraints.maxWidth;
          // number of columns
          const int columns = 2;
          // spacing from your GridView settings
          const double spacing = 20;
          // horizontal padding inside each card (sum of left+right)
          const double cardInnerPadding = 32; // matches AnimatedContainer padding in _PremiumStat
          // compute single tile width
          final double tileWidth = (totalWidth - (columns - 1) * spacing) / columns;
          // desired visual height for a tile (tweak this for look)
          final double desiredTileHeight = 120.0;
          // computed ratio
          final double aspect = tileWidth / desiredTileHeight;

          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspect.clamp(0.9, 2.4), // keep within sane bounds
            children: const [
              _PremiumStat('PURCHASED', '150', Color(0xFF00E5FF)),
              _PremiumStat('REFURB', '12', Color(0xFFFF5E78)),
              _PremiumStat('AVAILABLE', '95', Color(0xFF1DE9B6)),
              _PremiumStat('SOLD', '210', Color(0xFFA29BFE)),
            ],
          );
        }),
      ],
    );
  }
}

// ======================== _PremiumStat (ROBUST) ========================
class _PremiumStat extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  const _PremiumStat(this.label, this.value, this.accent);

  @override
  Widget build(BuildContext context) {
    // Ensure the tile is never too small when text scale is large
    final double textScale = MediaQuery.textScaleFactorOf(context).clamp(1.0, 1.2);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0F1C2E).withOpacity(0.95),
            const Color(0xFF1E2A38).withOpacity(0.98),
          ],
        ),
        border: Border.all(color: accent.withOpacity(0.5), width: 1.8),
        boxShadow: [
          BoxShadow(color: Colors.black87, offset: const Offset(8, 8), blurRadius: 24),
          BoxShadow(color: accent.withOpacity(0.3), offset: const Offset(-5, -5), blurRadius: 18),
          BoxShadow(color: accent.withOpacity(0.18), blurRadius: 38, spreadRadius: 4),
        ],
      ),
      child: Column(
        children: [
          // Label — allow it to wrap if necessary
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13 * textScale,
              color: Colors.white70,
              letterSpacing: 2.8,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),

          // Value — scale to available space and avoid overflow
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [accent, accent.withOpacity(0.7)],
                  ).createShader(bounds),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 42 * (1 / textScale), // compensate for scaled label
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// ========================================================================

// Everything below unchanged but small robustness fixes to avoid overflow in rows

class _FinancialAndActions extends StatelessWidget {
  const _FinancialAndActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: _glassBox(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('FINANCIAL SUMMARY',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
              const SizedBox(height: 24),
              _financeItem('Total Investments', '₹ 3,250,000', Colors.white70),
              _financeItem('Total Revenue', '₹ 4,100,000', Colors.cyanAccent),
              _financeItem('Net Profit', '₹ 935,200', Colors.greenAccent),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _actionButton('USER MANAGEMENT', Icons.person_rounded, () => Navigator.pushNamed(context, '/users')),
        const SizedBox(height: 16),
        _actionButton('VEHICLE MANAGEMENT', Icons.directions_car_rounded, () => Navigator.pushNamed(context, '/vehicles')),
        const SizedBox(height: 16),
        _actionButton('FINANCIAL OVERVIEW', Icons.pie_chart_rounded, () => Navigator.pushNamed(context, '/financial')),
      ],
    );
  }

  Widget _financeItem(String label, String value, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Flexible(
          flex: 2,
          child: Text(label, style: const TextStyle(fontSize: 15.5, color: Colors.white60, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 12),
        Flexible(
          flex: 3,
          child: FittedBox(
            alignment: Alignment.centerRight,
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: color, shadows: [Shadow(color: color.withOpacity(0.6), blurRadius: 14)])),
          ),
        ),
      ],
    ),
  );
}

Widget _actionButton(String text, IconData icon, VoidCallback onTap) => AnimatedScaleButton(
  onTap: onTap,
  child: Container(
    height: 72,
    margin: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      gradient: const LinearGradient(colors: [Color(0xFF0A1D37), Color(0xFF1E3A5F)]),
      border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 1.5),
      boxShadow: [
        BoxShadow(color: Colors.black87, offset: const Offset(6, 6), blurRadius: 18),
        BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 28, spreadRadius: 2),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.cyanAccent, size: 30),
            const SizedBox(width: 14),
            Flexible(
                child: Text(text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1))),
          ],
        ),
      ),
    ),
  ),
);

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: _glassBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.history_rounded, color: Colors.cyanAccent, size: 30),
            SizedBox(width: 12),
            Text('RECENT ACTIVITY', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
          ]),
          const SizedBox(height: 24),
          _activityRow('09:15', 'Vehicle purchase approved', Colors.greenAccent),
          _activityRow('13:22', 'Refurbishment completed', Colors.orangeAccent),
          _activityRow('07:13', 'Invoice #53273 generated', Colors.cyanAccent),
          _activityRow('18:45', 'New admin user added', Colors.purpleAccent),
        ],
      ),
    );
  }

  Widget _activityRow(String time, String text, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Text(time, style: const TextStyle(color: Colors.white54, fontSize: 13.5, fontWeight: FontWeight.w600)),
        const SizedBox(width: 16),
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500))),
      ],
    ),
  );
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 600;
      return isWide
          ? Row(children: [
        Expanded(child: _quickTile('NOTIFICATIONS', Icons.notifications_active_rounded)),
        const SizedBox(width: 20),
        Expanded(child: _quickTile('SYSTEM STATUS', Icons.bar_chart_rounded)),
      ])
          : Column(children: [
        _quickTile('NOTIFICATIONS', Icons.notifications_active_rounded),
        const SizedBox(height: 20),
        _quickTile('SYSTEM STATUS', Icons.bar_chart_rounded),
      ]);
    });
  }

  Widget _quickTile(String text, IconData icon) => AnimatedScaleButton(
    child: Container(
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(begin: Alignment.topLeft, colors: [Color(0xFF0F1C2E), Color(0xFF1A2A44)]),
        border: Border.all(color: Colors.cyan.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.8), offset: const Offset(8, 8), blurRadius: 20),
          BoxShadow(color: Colors.cyan.withOpacity(0.2), blurRadius: 40, spreadRadius: 3),
        ],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: Colors.cyanAccent, size: 36),
        const SizedBox(width: 16),
        Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)),
      ]),
    ),
  );
}

class _PremiumButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _PremiumButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AnimatedScaleButton(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(38),
          gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
          boxShadow: [
            BoxShadow(color: Colors.cyan.withOpacity(0.6), blurRadius: 40, spreadRadius: 5),
            BoxShadow(color: Colors.purple.withOpacity(0.5), offset: const Offset(0, 10), blurRadius: 30),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(38),
            onTap: onPressed,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _glassBox() {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(30),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.04)],
    ),
    border: Border.all(color: Colors.white.withOpacity(0.22), width: 1.6),
    boxShadow: [
      BoxShadow(color: Colors.black87, offset: const Offset(10, 10), blurRadius: 28),
      BoxShadow(color: Colors.cyan.withOpacity(0.22), blurRadius: 45, spreadRadius: 4),
    ],
  );
}

class AnimatedScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const AnimatedScaleButton({super.key, required this.child, this.onTap});

  @override
  State<AnimatedScaleButton> createState() => _AnimatedScaleButtonState();
}

class _AnimatedScaleButtonState extends State<AnimatedScaleButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: Transform.scale(scale: _scale, child: widget.child),
    );
  }
}
