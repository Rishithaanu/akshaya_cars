import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/app_colors.dart';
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
        // no id passed — stop loading and show defaults
        setState(() {
          loading = false;
        });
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
        setState(() {
          loading = false;
        });
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // safe top offset to push content below status bar + appbar when needed
    final double topOffset = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      // paint the body behind the app bar so the gradient reaches the status bar
      extendBodyBehindAppBar: true,
      // keep scaffold background transparent so our gradient is visible
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F2540)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Vehicle Overview',
          style: TextStyle(color: Color(0xFF0F2540), fontWeight: FontWeight.w700),
        ),
      ),

      // Use a full-height container so gradient fills area including behind appbar
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6FBFF), Color(0xFFEDF6FB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        // SafeArea top: false because we're intentionally drawing behind the app bar.
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            // push content down so it doesn't sit under the AppBar/status bar
            padding: EdgeInsets.only(left: 18, right: 18, top: topOffset, bottom: 18),
            child: loading
                ? const Center(child: SizedBox(height: 200, child: CircularProgressIndicator()))
                : _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final purchaseTs = vehicle?['purchaseDate'];
    String purchasedOn = '';
    if (purchaseTs is Timestamp) {
      final d = purchaseTs.toDate();
      purchasedOn = "${_monthName(d.month)} ${d.day}, ${d.year}";
    } else if (purchaseTs is DateTime) {
      final d = purchaseTs as DateTime;
      purchasedOn = "${_monthName(d.month)} ${d.day}, ${d.year}";
    }

    final purchaseAmount = (vehicle?['purchaseAmount'] ?? 0).toDouble();
    final refurbAmount = (vehicle?['refurbishmentAmount'] ?? 0).toDouble();
    final interestAmount = (vehicle?['interestAmount'] ?? 0).toDouble();
    final totalAmount = (vehicle?['totalAmount'] ?? 0).toDouble();
    final isActive = (vehicle?['isActive'] ?? true) as bool;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),

        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 12),
          child: Text(
            purchasedOn.isNotEmpty ? 'Purchased on $purchasedOn' : 'Purchase date not available',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Color(0xFF1E3649)),
          ),
        ),

        // Main rounded card (matching second image)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.06), offset: const Offset(0, 14), blurRadius: 30),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Inner rounded box for interest rate (white with subtle border)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE9EEF3)),
                    boxShadow: const [],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // left: label + big rate
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Current Interest Rate', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF16222E))),
                            SizedBox(height: 8),
                            Text('2.5% / month', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F2540))),
                          ],
                        ),
                      ),

                      // right: EDIT pill
                      Container(
                        margin: const EdgeInsets.only(left: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('EDIT', style: TextStyle(color: Color(0xFF606875), fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE6E9EE)),
                const SizedBox(height: 12),

                // value rows
                _rowItem('Purchase Amount', '₹${purchaseAmount.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                _rowItem('Refurbishment Amount', '₹${refurbAmount.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                _rowItem('Interest Amount', '₹${interestAmount.toStringAsFixed(2)}'),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE6E9EE)),
                const SizedBox(height: 12),

                // total + active badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: _totalItem('Total Amount', '₹${totalAmount.toStringAsFixed(2)}')),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFFDFF6E8) : const Color(0xFFFFF2F2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(isActive ? 'Active' : 'Inactive', style: TextStyle(color: isActive ? const Color(0xFF1F7A4D) : const Color(0xFFB84A4A), fontWeight: FontWeight.w600)),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Buttons row: Payments (outlined) + Add Vehicle (gradient pill)
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE6E9EE)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('PAYMENTS', style: TextStyle(color: Color(0xFF16222E), fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF5D6CFF), Color(0xFF6BD6FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: const Color(0xFF5D6CFF).withOpacity(0.22), blurRadius: 18, offset: const Offset(0, 10))],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/add_vehicle');
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('ADD VEHICLE', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ),
            )
          ],
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  // small helper for the rows
  Widget _rowItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, color: Color(0xFF2B3A45), fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF111827))),
      ],
    );
  }

  Widget _totalItem(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 15, color: Color(0xFF2B3A45), fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
    ]);
  }

  String _monthName(int month) {
    const names = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return names[month - 1];
  }
}
