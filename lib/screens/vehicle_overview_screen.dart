// lib/screens/vehicle_overview_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class VehicleOverviewScreen extends StatefulWidget {
  const VehicleOverviewScreen({super.key});

  @override
  State<VehicleOverviewScreen> createState() => _VehicleOverviewScreenState();
}

class _VehicleOverviewScreenState extends State<VehicleOverviewScreen> {
  Map<String, dynamic>? vehicle;
  bool loading = true;
  String? vehicleId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (vehicleId == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['id'] != null) {
        vehicleId = args['id'] as String;
        _loadVehicle();
      } else {
        setState(() => loading = false);
      }
    }
  }

  Future<void> _loadVehicle() async {
    setState(() => loading = true);
    try {
      final firebase = FirebaseService();
      final snap = await firebase.getVehicle(vehicleId!);
      if (snap.exists) {
        setState(() {
          vehicle = snap.data();
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          shaderCallback: (bounds) => const LinearGradient(colors: [Colors.cyan, Colors.purpleAccent]).createShader(bounds),
          child: const Text(
            'VEHICLE OVERVIEW',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 6, fontSize: 20, color: Colors.white),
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
          child: loading
              ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
              : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPurchaseDate(),
                const SizedBox(height: 28),
                _buildMainCard(),
                const SizedBox(height: 32),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPurchaseDate() {
    final purchaseTs = vehicle?['purchaseDate'];
    String purchasedOn = 'Purchase date not available';
    if (purchaseTs is Timestamp) {
      final d = purchaseTs.toDate();
      purchasedOn = "${_monthName(d.month)} ${d.day}, ${d.year}";
    } else if (purchaseTs is DateTime) {
      final d = purchaseTs as DateTime;
      purchasedOn = "${_monthName(d.month)} ${d.day}, ${d.year}";
    }

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        'Purchased on $purchasedOn',
        style: const TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildMainCard() {
    final purchaseAmount = (vehicle?['purchaseAmount'] ?? 0).toDouble();
    final refurbAmount = (vehicle?['refurbishmentAmount'] ?? 0).toDouble();
    final interestAmount = (vehicle?['interestAmount'] ?? 0).toDouble();
    final totalAmount = (vehicle?['totalAmount'] ?? 0).toDouble();
    final isActive = (vehicle?['isActive'] ?? true) as bool;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [Color(0xFF0F1C2E), Color(0xFF1E2A38)]),
        border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 1.8),
        boxShadow: [
          BoxShadow(color: Colors.black87, offset: const Offset(10, 10), blurRadius: 28),
          BoxShadow(color: Colors.cyan.withOpacity(0.35), blurRadius: 45, spreadRadius: 4),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Interest Rate Box
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withOpacity(0.07),
                border: Border.all(color: Colors.cyanAccent.withOpacity(0.6)),
                boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.3), blurRadius: 20)],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Current Interest Rate', style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
                        SizedBox(height: 8),
                        Text('2.5% / month', style: TextStyle(color: Colors.cyanAccent, fontSize: 28, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.cyanAccent)),
                    child: const Text('EDIT', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Divider(color: Colors.white24),

            _amountRow('Purchase Amount', '₹${purchaseAmount.toStringAsFixed(0)}'),
            _amountRow('Refurbishment Amount', '₹${refurbAmount.toStringAsFixed(0)}'),
            _amountRow('Interest Amount', '₹${interestAmount.toStringAsFixed(0)}'),

            const SizedBox(height: 20),
            const Divider(color: Colors.white24),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Amount', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text('₹${totalAmount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.greenAccent.withOpacity(0.25) : Colors.redAccent.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isActive ? Colors.greenAccent : Colors.redAccent),
                  ),
                  child: Text(
                    isActive ? 'ACTIVE' : 'INACTIVE',
                    style: TextStyle(color: isActive ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 16, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: AnimatedScaleButton(
            onTap: () {
              // Navigate to payments
            },
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white38),
                boxShadow: [BoxShadow(color: Colors.black87, offset: const Offset(6, 6), blurRadius: 16)],
              ),
              child: const Center(child: Text('PAYMENTS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 2))),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AnimatedScaleButton(
            onTap: () => Navigator.pushNamed(context, '/add_vehicle'),
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.7), blurRadius: 30, spreadRadius: 5)],
              ),
              child: const Center(child: Text('ADD VEHICLE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 2))),
            ),
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return names[month - 1];
  }
}

// Reusable animated button (same as your other screens)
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
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: Transform.scale(scale: _scale, child: widget.child),
    );
  }
}