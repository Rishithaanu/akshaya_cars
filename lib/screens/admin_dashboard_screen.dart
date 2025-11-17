// lib/screens/admin_dashboard_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_widgets.dart';
import '../common/custom_button.dart';

/// Admin dashboard — responsive, polished, and overflow-safe.
/// Uniform stat tiles (equal width/height) and consistent spacing.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = user?.email?.toLowerCase() == 'admin@gmail.com';
    if (!isAdmin) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return const Scaffold(body: SizedBox.shrink());
    }

    return AppWidgets.backgroundScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
          title: const Text('Admin Dashboard'),
          actions: [
            IconButton(
              tooltip: 'Logout',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
            const SizedBox(width: 8),
          ],
        ),

        // Center + ConstrainedBox ensures identical left/right space on wide screens.
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // Top stats card (updated to avoid overflow & center tiles)
                  const _TopStatsCard(),

                  const SizedBox(height: 18),

                  // Responsive two-column area: on narrow screens it stacks
                  LayoutBuilder(builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 760;
                    return isWide
                        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(flex: 6, child: _LeftColumn()),
                      const SizedBox(width: 18),
                      Expanded(flex: 4, child: _RightColumn()),
                    ])
                        : Column(children: [
                      _LeftColumn(),
                      const SizedBox(height: 14),
                      _RightColumn(),
                    ]);
                  }),

                  const SizedBox(height: 18),

                  // Action grid (responsive and overflow-safe)
                  const _ActionGridResponsive(),

                  const SizedBox(height: 22),

                  // Big Next button centered and full width (won't overflow)
                  SizedBox(
                    width: double.infinity,
                    height: 68,
                    child: CustomButton(
                      label: 'Next',
                      onPressed: () => Navigator.pushNamed(context, '/financial'),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top stats card — uses Wrap with centered alignment and adaptive tile sizing.
class _TopStatsCard extends StatelessWidget {
  const _TopStatsCard();

  @override
  Widget build(BuildContext context) {
    // Slightly increased vertical padding to avoid clipping on small screens
    return Container(
      decoration: _cardDecoration(radius: 16),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total number of vehicles',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),

        // Use LayoutBuilder to measure available width and compute tile size so
        // tiles never overflow. Wrap is centered for equal left/right spacing.
        LayoutBuilder(builder: (context, constraints) {
          final available = constraints.maxWidth;
          const spacing = 12.0;

          // Decide how many columns to show. Lower threshold so typical phones get 2 columns.
          // Minimum tile width we want is 120; for two columns we require:
          // 2 * minWidth + spacing <= available -> available >= 252
          final columns = available >= 252 ? 2 : 1;

          // compute tile width so columns fit within available width
          final tileWidth = (available - (spacing * (columns - 1))) / columns;
          // clamp to a sensible range (keeps uniform look)
          final clampedTileWidth = tileWidth.clamp(120.0, 180.0);

          // tile height ratio (kept slightly rectangular)
          final tileHeight = clampedTileWidth * 0.78;

          return Wrap(
            alignment: WrapAlignment.center, // centers tiles horizontally
            spacing: spacing,
            runSpacing: spacing,
            children: [
              _StatTile(label: 'Purchased', value: '150', width: clampedTileWidth, height: tileHeight),
              _StatTile(label: 'In Refurbishment', value: '12', width: clampedTileWidth, height: tileHeight),
              _StatTile(label: 'Available for Sale', value: '95', width: clampedTileWidth, height: tileHeight),
              _StatTile(label: 'Sold', value: '210', width: clampedTileWidth, height: tileHeight),
            ],
          );
        }),
      ]),
    );
  }
}

/// Single stat tile with explicit width/height to ensure uniformity.
class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final double width;
  final double height;

  const _StatTile({required this.label, required this.value, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withOpacity(0.06)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

/// Left column containing Financial summary + quick action buttons
class _LeftColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        decoration: _cardDecoration(radius: 14),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Financial Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 420;
            return isNarrow
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _financialLine('Total Investments', '₹ 3,250 000'),
              const SizedBox(height: 12),
              _financialLine('Total Sarecreus', '₹ 4,100 000'),
              const SizedBox(height: 12),
              _financialLine('Profit / Loss', '₹ 935,200'),
            ])
                : Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _financialLine('Total Investments', '₹ 3,250 000'),
                  const SizedBox(height: 10),
                  _financialLine('Total Sarecreus', '₹ 4,100 000'),
                  const SizedBox(height: 10),
                  _financialLine('Profit / Loss', '₹ 935,200'),
                ]),
              ),
              const SizedBox(width: 14),
              Container(width: 1, height: 120, color: Colors.grey.withOpacity(0.08)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('Recent Activity', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 8),
                  Text('09:15    Vehicle purchase approved', style: TextStyle(height: 1.4)),
                  SizedBox(height: 6),
                  Text('13:22    Refurbishment phase completed', style: TextStyle(height: 1.4)),
                  SizedBox(height: 6),
                  Text('07:13    Vehicle invoice ID 53273', style: TextStyle(height: 1.4)),
                ]),
              ),
            ]);
          })
        ]),
      ),
      const SizedBox(height: 14),

      // Primary action buttons — stacked, full width and identical size
      _PrimaryActionsGroup(),
    ]);
  }

  Widget _financialLine(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontSize: 13)),
    const SizedBox(height: 6),
    Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}

/// Group of uniform primary action buttons (ensures identical width & height)
class _PrimaryActionsGroup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Buttons are full-width and share the same height & style
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _uniformPrimaryButton(context, 'User management', icon: Icons.person, onTap: () => Navigator.pushNamed(context, '/users')),
      const SizedBox(height: 12),
      _uniformPrimaryButton(context, 'Vehicle management', icon: Icons.directions_car, onTap: () => Navigator.pushNamed(context, '/vehicles')),
      const SizedBox(height: 12),
      _uniformPrimaryButton(context, 'Financial Overview', icon: Icons.pie_chart, onTap: () => Navigator.pushNamed(context, '/financial')),
    ]);
  }

  Widget _uniformPrimaryButton(BuildContext context, String label, {IconData? icon, required VoidCallback onTap}) {
    return SizedBox(
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          elevation: 8,
          shadowColor: const Color(0xFF3A64FF).withOpacity(0.18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          backgroundColor: Colors.transparent,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF5BB0FF), Color(0xFF3A64FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: const Color(0xFF3A64FF).withOpacity(0.06), offset: const Offset(0, 10), blurRadius: 22)],
          ),
          child: Container(
            alignment: Alignment.center,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 12)],
              Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Right column (Recent Activity large card)
class _RightColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(radius: 14),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recent Activity', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        const SizedBox(height: 12),
        _activityRow('09:15', 'Vehicle purchase approved', '09:15'),
        const SizedBox(height: 8),
        _activityRow('13:22', 'Refurbishment phase completed', '13:22'),
        const SizedBox(height: 8),
        _activityRow('07:13', 'Vehicle invoice ID 53273', '07:15'),
        const SizedBox(height: 8),
        _activityRow('13:15', 'Vehicle purchase approved', '18:15'),
        const SizedBox(height: 8),
        _activityRow('18:45', 'Approval, approval', ''),
      ]),
    );
  }

  Widget _activityRow(String left, String text, String right) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 62, child: Text(left, style: const TextStyle(color: Colors.black54))),
      Expanded(child: Text(text, style: const TextStyle(color: Colors.black87))),
      SizedBox(width: 60, child: Text(right, textAlign: TextAlign.right, style: const TextStyle(color: Colors.black54))),
    ]);
  }
}

/// Responsive action grid widget — avoids overflow by measuring space and switching layout
class _ActionGridResponsive extends StatelessWidget {
  const _ActionGridResponsive({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 12.0;
      const minButtonWidth = 160.0;
      final available = constraints.maxWidth;
      final twoColumns = available >= (minButtonWidth * 2 + gap);

      if (twoColumns) {
        final btnWidth = (available - gap) / 2;
        return Row(
          children: [
            SizedBox(width: btnWidth, child: _roundedSoftButton('Notifications & Alerts', icon: Icons.notifications, onTap: () {})),
            const SizedBox(width: gap),
            SizedBox(width: btnWidth, child: _roundedSoftButton('System Updates', icon: Icons.system_update_alt, onTap: () {})),
          ],
        );
      } else {
        return Column(
          children: [
            _roundedSoftButton('Notifications & Alerts', icon: Icons.notifications, onTap: () {}),
            const SizedBox(height: gap),
            _roundedSoftButton('System Updates', icon: Icons.system_update_alt, onTap: () {}),
          ],
        );
      }
    });
  }
}

Widget _roundedSoftButton(String label, {IconData? icon, required VoidCallback onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.035), offset: const Offset(0, 10), blurRadius: 28),
          BoxShadow(color: Colors.white.withOpacity(0.9), offset: const Offset(-8, -8), blurRadius: 20),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.06)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87))),
      ]),
    ),
  );
}

BoxDecoration _cardDecoration({double radius = 12}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, 18), blurRadius: 36),
      BoxShadow(color: Colors.white.withOpacity(0.95), offset: const Offset(-8, -8), blurRadius: 24),
    ],
  );
}
