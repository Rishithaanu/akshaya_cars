// lib/screens/financial_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/app_colors.dart';
import '../services/firebase_service.dart';

class FinancialScreen extends StatefulWidget {
  const FinancialScreen({super.key});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen> {
  // controller for the horizontal table scrollbar + scroller
  late final ScrollController _hScrollController;

  @override
  void initState() {
    super.initState();
    _hScrollController = ScrollController();
  }

  @override
  void dispose() {
    _hScrollController.dispose();
    super.dispose();
  }

  // helper to format currency simple
  String _fmt(double v) {
    // keep two decimals; you can change formatting to locale if needed
    return v.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final tableMinWidth = screenWidth < 720 ? 720.0 : screenWidth - 80;

    final firebase = FirebaseService();

    return Scaffold(
      backgroundColor: const Color(0xFFF6FBFF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Color(0xFF0F2540)), onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: const Text(
          'Financial Management &\nInterest Calculation',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0F2540)),
        ),
        actions: [IconButton(icon: const Icon(Icons.more_vert, color: Color(0xFF0F2540)), onPressed: () {})],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 8),

            // Current interest rate card (static label, editable action placeholder)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF4AA1FF), Color(0xFF7FB9FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), offset: const Offset(0, 12), blurRadius: 30)],
              ),
              child: Row(children: [
                const Expanded(child: Text('Current Interest Rate', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), offset: Offset(0, 6), blurRadius: 12)],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('2.5%', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(width: 8),
                    InkWell(onTap: () {}, child: const Icon(Icons.edit, size: 18, color: Colors.grey)),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 18),

            // Interest Calculation Overview - dynamic from Firestore
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), offset: const Offset(0, 12), blurRadius: 30)]),
              clipBehavior: Clip.hardEdge,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: const BorderRadius.vertical(top: Radius.circular(14))),
                  child: const Text('Interest Calculation Overview', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                ),

                // Table area: use StreamBuilder to read vehicles
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: firebase.vehicles().orderBy('createdAt', descending: true).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text('Error loading vehicles: ${snapshot.error}'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
                      }

                      final docs = snapshot.data!.docs;

                      if (docs.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No vehicles found. Add a vehicle to see calculations.'),
                        );
                      }

                      // Build table rows dynamically
                      final rows = <TableRow>[];

                      // header row
                      rows.add(const TableRow(children: [
                        Padding(padding: EdgeInsets.all(10), child: Text('Vehicle', style: TextStyle(fontWeight: FontWeight.w700))),
                        Padding(padding: EdgeInsets.all(10), child: Text('Name', style: TextStyle(fontWeight: FontWeight.w700))),
                        Padding(padding: EdgeInsets.all(10), child: Text('Purchase Amount', style: TextStyle(fontWeight: FontWeight.w700))),
                        Padding(padding: EdgeInsets.all(10), child: Text('Refurb. Amount', style: TextStyle(fontWeight: FontWeight.w700))),
                        Padding(padding: EdgeInsets.all(10), child: Text('Interest Amount', style: TextStyle(fontWeight: FontWeight.w700))),
                        Padding(padding: EdgeInsets.all(10), child: Text('Total Amount', style: TextStyle(fontWeight: FontWeight.w700))),
                      ]));

                      // iterate documents
                      for (final doc in docs) {
                        final data = doc.data();

                        final name = (data['vehicleName'] ?? '') as String;
                        final purchaseRaw = data['purchaseAmount'];
                        final refurbRaw = data['refurbishmentAmount'];
                        final purchaseAmount = (purchaseRaw is num) ? purchaseRaw.toDouble() : double.tryParse('$purchaseRaw') ?? 0.0;
                        final refurbAmount = (refurbRaw is num) ? refurbRaw.toDouble() : double.tryParse('$refurbRaw') ?? 0.0;

                        DateTime purchaseDate;
                        final purchaseTs = data['purchaseDate'];
                        if (purchaseTs is Timestamp) {
                          purchaseDate = purchaseTs.toDate();
                        } else if (purchaseTs is DateTime) {
                          purchaseDate = purchaseTs;
                        } else {
                          purchaseDate = DateTime.now();
                        }

                        // days elapsed since purchase
                        final now = DateTime.now();
                        final days = now.difference(purchaseDate).inDays;
                        final effectiveDays = days > 0 ? days.toDouble() : 0.0;

                        // monthly interest rate 2.5% -> 0.025
                        const monthlyRate = 0.025;
                        final principal = purchaseAmount + refurbAmount;
                        final interestAmount = principal * monthlyRate * (effectiveDays / 30.0);
                        final totalAmount = principal + interestAmount;

                        rows.add(TableRow(children: [
                          Padding(padding: const EdgeInsets.all(10), child: Text(name.isNotEmpty ? name : '(no name)')),
                          Padding(padding: const EdgeInsets.all(10), child: Text(name.isNotEmpty ? name : '(no name)')), // you can replace second column with other label if needed
                          Padding(padding: const EdgeInsets.all(10), child: Text('₹${_fmt(purchaseAmount)}')),
                          Padding(padding: const EdgeInsets.all(10), child: Text('₹${_fmt(refurbAmount)}')),
                          Padding(padding: const EdgeInsets.all(10), child: Text('₹${_fmt(interestAmount)}')),
                          Padding(padding: const EdgeInsets.all(10), child: Text('₹${_fmt(totalAmount)}')),
                        ]));
                      }

                      return Scrollbar(
                        controller: _hScrollController, // fixes the thumbVisibility assertion
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          controller: _hScrollController,
                          scrollDirection: Axis.horizontal,
                          child: Container(
                            constraints: BoxConstraints(minWidth: tableMinWidth),
                            child: Table(
                              columnWidths: const {
                                0: FixedColumnWidth(140),
                                1: FixedColumnWidth(180),
                                2: FixedColumnWidth(140),
                                3: FixedColumnWidth(140),
                                4: FixedColumnWidth(140),
                                5: FixedColumnWidth(160),
                              },
                              border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade200, width: 1)),
                              children: rows,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 18),

            // Payments card (unchanged)
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), offset: const Offset(0, 12), blurRadius: 30)]),
              clipBehavior: Clip.hardEdge,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: const BorderRadius.vertical(top: Radius.circular(14))),
                  child: const Text('Payment Transactions Monitoring', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                    SizedBox(height: 6),
                    Text('• Payments to Sellers/Vendors'),
                    SizedBox(height: 8),
                    Text('• Payments from Buyers'),
                    SizedBox(height: 8),
                    Text('• Pending Payment Alerts'),
                    SizedBox(height: 8),
                    Text('• View / Edit / Delete'),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 22),

            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download_rounded),
                  label: const Padding(padding: EdgeInsets.symmetric(vertical: 10.0), child: Text('Export', style: TextStyle(fontWeight: FontWeight.w600))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    shadowColor: AppColors.primary.withOpacity(0.18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.insert_drive_file),
                  label: const Padding(padding: EdgeInsets.symmetric(vertical: 10.0), child: Text('Report', style: TextStyle(fontWeight: FontWeight.w600))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    shadowColor: AppColors.primary.withOpacity(0.18),
                  ),
                ),
              ),
            ]),

            const SizedBox(height: 22),

            Center(
              child: SizedBox(
                width: media.size.width * 0.72,
                height: 64,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/next'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 22,
                    shadowColor: AppColors.primary.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
                    textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  child: const Text('Next'),
                ),
              ),
            ),

            const SizedBox(height: 26),
          ]),
        ),
      ),
    );
  }
}
