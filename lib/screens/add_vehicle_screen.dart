// lib/screens/add_vehicle_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final nameC = TextEditingController();
  final dateC = TextEditingController(text: '05/10/2023');
  final amountC = TextEditingController();
  final rateC = TextEditingController();
  final notesC = TextEditingController();

  bool isActive = true;

  @override
  void dispose() {
    nameC.dispose();
    dateC.dispose();
    amountC.dispose();
    rateC.dispose();
    notesC.dispose();
    super.dispose();
  }

  void _onSave() async {
    try {
      final purchase = double.tryParse(amountC.text.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
      final refurb = double.tryParse(rateC.text.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;

      DateTime purchaseDate;
      try {
        final parts = dateC.text.split('/');
        final d = int.parse(parts[0]);
        final m = int.parse(parts[1]);
        final y = int.parse(parts[2]);
        purchaseDate = DateTime(y, m, d);
      } catch (_) {
        purchaseDate = DateTime.now();
      }

      final now = DateTime.now();
      final days = now.difference(purchaseDate).inDays;
      final effectiveDays = days > 0 ? days.toDouble() : 0.0;
      const monthlyRate = 0.025;

      final principal = purchase + refurb;
      final interestAmount = principal * monthlyRate * (effectiveDays / 30.0);
      final totalAmount = principal + interestAmount;

      final data = <String, dynamic>{
        'vehicleName': nameC.text,
        'purchaseDate': Timestamp.fromDate(purchaseDate),
        'purchaseAmount': purchase,
        'refurbishmentAmount': refurb,
        'interestAmount': interestAmount,
        'totalAmount': totalAmount,
        'notes': notesC.text,
        'isActive': isActive,
        'createdAt': FieldValue.serverTimestamp(),
      };

      final firebase = FirebaseService();
      final docRef = await firebase.createVehicle(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vehicle added successfully!')));
        Navigator.pushReplacementNamed(context, '/vehicles', arguments: {'id': docRef.id});
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  void _onReset() {
    setState(() {
      nameC.clear();
      dateC.text = '05/10/2023';
      amountC.clear();
      rateC.text = '';
      notesC.clear();
      isActive = true;
    });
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
            'ADD VEHICLE',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 6, fontSize: 21, color: Colors.white),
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
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.directions_car_rounded, size: 80, color: Colors.cyanAccent),
              const SizedBox(height: 12),
              const Text('Add New Vehicle', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),

              const SizedBox(height: 32),

              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(colors: [Color(0xFF0F1C2E), Color(0xFF1E2A38)]),
                    border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 1.8),
                    boxShadow: [
                      BoxShadow(color: Colors.black87, offset: const Offset(10, 10), blurRadius: 28),
                      BoxShadow(color: Colors.cyan.withOpacity(0.35), blurRadius: 45, spreadRadius: 4),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _neonField(label: 'Vehicle Name', controller: nameC, hint: 'e.g. Maruti Swift', prefixIcon: Icons.directions_car_rounded),
                        const SizedBox(height: 20),
                        _neonField(
                          label: 'Purchase Date',
                          controller: dateC,
                          hint: 'DD/MM/YYYY',
                          prefixIcon: Icons.calendar_today_rounded,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(DateTime.now().year + 5),
                              builder: (context, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: Colors.cyanAccent)), child: child!),
                            );
                            if (picked != null) {
                              dateC.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                        _neonField(label: 'Purchase Amount', controller: amountC, hint: '₹ 5,50,000', prefixText: '₹ ', keyboardType: TextInputType.number),
                        const SizedBox(height: 20),
                        _neonField(label: 'Refurbishment Amount', controller: rateC, hint: '₹ 85,000 (optional)', prefixText: '₹ ', keyboardType: TextInputType.number),
                        const SizedBox(height: 20),

                        const Text('Notes', style: TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: const LinearGradient(colors: [Color(0xFF1E2A38), Color(0xFF0F1C2E)]),
                            border: Border.all(color: Colors.cyan.withOpacity(0.4)),
                            boxShadow: [BoxShadow(color: Colors.black87, offset: const Offset(4, 4), blurRadius: 12)],
                          ),
                          child: TextField(
                            controller: notesC,
                            maxLines: 4,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Any additional notes...',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Vehicle Status', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                            Transform.scale(
                              scale: 1.2,
                              child: Switch(
                                value: isActive,
                                activeColor: Colors.cyanAccent,
                                onChanged: (v) => setState(() => isActive = v),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        Row(
                          children: [
                            Expanded(
                              child: AnimatedScaleButton(
                                onTap: _onSave,
                                child: Container(
                                  height: 66,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.7), blurRadius: 30, spreadRadius: 5)],
                                  ),
                                  child: const Center(
                                    child: Text('SAVE VEHICLE', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            AnimatedScaleButton(
                              onTap: _onReset,
                              child: Container(
                                height: 66, width: 66,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white38),
                                ),
                                child: const Icon(Icons.refresh_rounded, color: Colors.white, size: 30),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _neonField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    String? prefixText,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, color: Colors.white70, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF1E2A38), Color(0xFF0F1C2E)]),
              border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 1.5),
              boxShadow: [
                BoxShadow(color: Colors.black87, offset: const Offset(4, 4), blurRadius: 12),
                BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 20),
              ],
            ),
            child: Row(
              children: [
                if (prefixIcon != null) ...[
                  Icon(prefixIcon, color: Colors.cyanAccent),
                  const SizedBox(width: 12),
                ],
                if (prefixText != null)
                  Text(prefixText, style: const TextStyle(color: Colors.cyanAccent, fontSize: 18, fontWeight: FontWeight.bold)),
                Expanded(
                  child: TextField(
                    controller: controller,
                    readOnly: readOnly,
                    keyboardType: keyboardType,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Reusable animated button (same across all your screens)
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