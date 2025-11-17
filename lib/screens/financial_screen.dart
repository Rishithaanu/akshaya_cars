// lib/screens/financial_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class FinancialScreen extends StatefulWidget {
  const FinancialScreen({super.key});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen>
    with TickerProviderStateMixin {
  late final ScrollController _hScrollController;
  AnimationController? _pulseController;

  @override
  void initState() {
    super.initState();
    _hScrollController = ScrollController();

    // initialize pulse controller; keep it nullable to avoid late-init errors
    _pulseController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _hScrollController.dispose();
    _pulseController?.dispose();
    super.dispose();
  }

  String _fmt(double v) => v.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    final firebase = FirebaseService();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.cyanAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.cyanAccent, Colors.purpleAccent, Colors.cyan],
          ).createShader(bounds),
          child: const Text(
            'FINANCIAL OVERVIEW',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 8, fontSize: 18),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B1020), Color(0xFF1A0B2E), Color(0xFF0F1C3A), Color(0xFF0D1B2A)],
            stops: [0.0, 0.4, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Interest Rate Card
                _buildInterestRateCard(),
                const SizedBox(height: 28),

                // Interest Calculation Table
                _buildHolographicTable(firebase),
                const SizedBox(height: 32),

                // Payments Monitoring Card
                _buildPaymentsCard(),
                const SizedBox(height: 40),

                // Action Buttons
                _buildActionButtons(),
                const SizedBox(height: 32),

                // Next Button
                Center(child: _buildNextButton()),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInterestRateCard() {
    return AnimatedBuilder(
      // use controller if available; otherwise fallback to a stopped animation
      animation: _pulseController ?? kAlwaysDismissedAnimation,
      builder: (context, child) {
        // use controller value safely (0.0 if null)
        final pulseValue = _pulseController?.value ?? 0.0;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
            boxShadow: [
              BoxShadow(color: Colors.cyanAccent.withOpacity(0.6 + 0.3 * pulseValue), blurRadius: 50, spreadRadius: 10),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('CURRENT INTEREST RATE', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 2)),
                    SizedBox(height: 8),
                    Text('2.5%', style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900)),
                    Text('/ month', style: TextStyle(color: Colors.white70, fontSize: 18)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white)),
                child: Row(
                  children: const [
                    Text('EDIT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                    SizedBox(width: 8),
                    Icon(Icons.edit_rounded, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHolographicTable(FirebaseService firebase) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [Color(0xFF0F1C2E), Color(0xFF1E2A38)]),
        border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black87, offset: const Offset(12, 12), blurRadius: 32),
          BoxShadow(color: Colors.cyan.withOpacity(0.4), blurRadius: 60),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('INTEREST CALCULATION OVERVIEW', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2)),
          const SizedBox(height: 20),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: firebase.vehicles().orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('Error loading data', style: TextStyle(color: Colors.redAccent));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));

              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('No vehicles added yet.\nAdd a vehicle to see live calculations.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 18)),
                );
              }

              return Scrollbar(
                controller: _hScrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _hScrollController,
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 60,
                    dataRowHeight: 70,
                    headingTextStyle: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                    columns: const [
                      DataColumn(label: Text('VEHICLE')),
                      DataColumn(label: Text('PURCHASE')),
                      DataColumn(label: Text('REFURB')),
                      DataColumn(label: Text('INTEREST')),
                      DataColumn(label: Text('TOTAL')),
                    ],
                    rows: docs.map((doc) {
                      final data = doc.data();
                      final name = (data['vehicleName'] ?? 'Unknown') as String;

                      final purchaseAmount = (data['purchaseAmount'] as num?)?.toDouble() ?? 0.0;
                      final refurbAmount = (data['refurbishmentAmount'] as num?)?.toDouble() ?? 0.0;

                      DateTime purchaseDate = DateTime.now();
                      final ts = data['purchaseDate'];
                      if (ts is Timestamp) purchaseDate = ts.toDate();
                      else if (ts is DateTime) purchaseDate = ts;

                      final days = DateTime.now().difference(purchaseDate).inDays;
                      final interest = (purchaseAmount + refurbAmount) * 0.025 * (days > 0 ? days / 30.0 : 0);
                      final total = purchaseAmount + refurbAmount + interest;

                      return DataRow(
                        cells: [
                          DataCell(Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                          DataCell(Text('₹${_fmt(purchaseAmount)}', style: const TextStyle(color: Colors.cyanAccent))),
                          DataCell(Text('₹${_fmt(refurbAmount)}', style: const TextStyle(color: Colors.purpleAccent))),
                          DataCell(Text('₹${_fmt(interest)}', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w800))),
                          DataCell(Text('₹${_fmt(total)}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white24),
        boxShadow: [BoxShadow(color: Colors.black87, offset: const Offset(8, 8), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('PAYMENT TRANSACTIONS MONITORING', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2)),
          SizedBox(height: 20),
          Text('• Payments to Sellers / Vendors', style: TextStyle(color: Colors.white60, fontSize: 16)),
          SizedBox(height: 12),
          Text('• Payments from Buyers', style: TextStyle(color: Colors.white60, fontSize: 16)),
          SizedBox(height: 12),
          Text('• Pending Payment Alerts', style: TextStyle(color: Colors.white60, fontSize: 16)),
          SizedBox(height: 12),
          Text('• View / Edit / Delete Transactions', style: TextStyle(color: Colors.white60, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        // Expanded(
        //   child: AnimatedScaleButton(
        //     onTap: () {},
        //     child: Container(
        //       height: 70,
        //       decoration: BoxDecoration(
        //         color: Colors.white.withOpacity(0.1),
        //         borderRadius: BorderRadius.circular(30),
        //         border: Border.all(color: Colors.white38),
        //         boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.4), blurRadius: 20)],
        //       ),
        //       // child: Row(
        //       //   mainAxisAlignment: MainAxisAlignment.center,
        //       //   children: const [
        //       //     Icon(Icons.download_rounded, color: Colors.cyanAccent),
        //       //     SizedBox(width: 12),
        //       //     Text('EXPORT DATA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        //       //   ],
        //       // ),
        //     ),
        //   ),
        // ),
        const SizedBox(width: 16),
        // Expanded(
        //   child: AnimatedScaleButton(
        //     onTap: () {},
        //     child: Container(
        //       height: 70,
        //       decoration: BoxDecoration(
        //         color: Colors.white.withOpacity(0.1),
        //         borderRadius: BorderRadius.circular(30),
        //         border: Border.all(color: Colors.white38),
        //         boxShadow: [BoxShadow(color: Colors.purpleAccent.withOpacity(0.4), blurRadius: 20)],
        //       ),
        //       // child: Row(
        //       //   mainAxisAlignment: MainAxisAlignment.center,
        //       //   children: const [
        //       //     Icon(Icons.insert_drive_file_rounded, color: Colors.purpleAccent),
        //       //     SizedBox(width: 12),
        //       //     Text('GENERATE REPORT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        //       //   ],
        //       // ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildNextButton() {
    return AnimatedScaleButton(
      onTap: () => Navigator.pushNamed(context, '/next'),
      child: AnimatedScaleButton(
        onTap: () => Navigator.pushNamed(context, '/next'),
        child: Container(
          height: 80,
          width: 280,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.8), blurRadius: 40, spreadRadius: 10)],
          ),
          child: const Center(
            child: Text('NEXT', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
          ),
        ),
      ),
    );
  }
}

// Reusable animated button (same as all your screens)
class AnimatedScaleButton extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;
  const AnimatedScaleButton({super.key, this.onTap, required this.child});

  @override
  State<AnimatedScaleButton> createState() => _AnimatedScaleButtonState();
}

class _AnimatedScaleButtonState extends State<AnimatedScaleButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.94),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: Transform.scale(scale: _scale, child: widget.child),
    );
  }
}
