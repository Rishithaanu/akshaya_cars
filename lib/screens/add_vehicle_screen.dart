// lib/screens/add_vehicle_screen.dart
import 'package:flutter/material.dart';
import '../core/app_colors.dart'; // optional: if you have colors; otherwise remove import

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final nameC = TextEditingController();
  final dateC = TextEditingController(text: '05/10/2023');
  final amountC = TextEditingController();
  final rateC = TextEditingController(text: '7.25%');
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

  void _onSave() {
    // TODO: wire Firestore save logic here
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved (demo)')));
  }

  void _onReset() {
    setState(() {
      nameC.clear();
      dateC.text = '05/10/2023';
      amountC.clear();
      rateC.text = '7.25%';
      notesC.clear();
      isActive = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = 16.0;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(context)),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // gentle vertical gradient similar to design
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF8FBFF), Color(0xFFF2F6FB)]),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 26),
              // title area with soft avatar-ish spacing
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: const [
                    SizedBox(height: 6),
                    Text('Add Vehicle', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF0F2540))),
                    SizedBox(height: 14),
                  ],
                ),
              ),

              // Card container with rounded top that holds the form
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(radius), topRight: Radius.circular(radius)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 18, offset: const Offset(0, -6))],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  child: SingleChildScrollView(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const SizedBox(height: 6),

                      const Text('Vehicle Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _beautifulField(controller: nameC, hint: 'Vehicle Name', prefix: const Icon(Icons.directions_car, color: Color(0xFF2B78F6))),

                      const SizedBox(height: 14),
                      const Text('Purchase Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _beautifulField(controller: dateC, hint: '05/10/2023', prefix: const Icon(Icons.calendar_today, color: Color(0xFF2B78F6)), readOnly: true, onTap: () async {
                        // show date picker
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.tryParse('2023-10-05') ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(DateTime.now().year + 5),
                        );
                        if (picked != null) {
                          dateC.text = "${picked.day.toString().padLeft(2,'0')}/${picked.month.toString().padLeft(2,'0')}/${picked.year}";
                        }
                      }),

                      const SizedBox(height: 14),
                      const Text('Purchase Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _beautifulField(controller: amountC, hint: 'Purchase Amount', prefix: const Text('₹', style: TextStyle(fontSize: 20, color: Color(0xFF2B78F6))), keyboardType: TextInputType.number),

                      const SizedBox(height: 14),
                      const Text('Interest Rate', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _beautifulField(controller: rateC, hint: '7.25%', prefix: const Text('%', style: TextStyle(fontSize: 20, color: Color(0xFF2B78F6))), keyboardType: TextInputType.text),

                      const SizedBox(height: 14),
                      const Text('Notes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
                        ),
                        child: TextField(
                          controller: notesC,
                          maxLines: 5,
                          decoration: InputDecoration(
                            hintText: 'Notes',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Status card (big white rounded card with status inside)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade100),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 14, offset: const Offset(0, 8))],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                            GestureDetector(
                              onTap: () => setState(() => isActive = !isActive),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isActive ? const Color(0xFFEEF7FF) : const Color(0xFFFFF2F2),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: isActive ? const Color(0xFF6D4CFF).withOpacity(0.18) : Colors.red.withOpacity(0.06)),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 6))],
                                ),
                                child: Row(
                                  children: [
                                    Icon(isActive ? Icons.check_circle : Icons.remove_circle_outline, size: 18, color: isActive ? const Color(0xFF6D4CFF) : const Color(0xFFB84A4A)),
                                    const SizedBox(width: 8),
                                    Text(isActive ? 'Active' : 'Inactive', style: TextStyle(color: isActive ? const Color(0xFF6D4CFF) : const Color(0xFFB84A4A), fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Buttons row
                      Row(children: [
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: _onSave,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                              // gradient-looking background using a container behind the button
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF6D4CFF), Color(0xFF6DD8FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(color: const Color(0xFF6D4CFF).withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 10))],
                              ),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 56),
                                alignment: Alignment.center,
                                child: const Text('Save', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _onReset,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: const Text('Reset', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                            ),
                          ),
                        ),
                      ]),

                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _beautifulField({
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    Widget? prefix,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: InkWell(
          onTap: readOnly ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Row(children: [
            if (prefix != null) ...[
              Padding(padding: const EdgeInsets.only(left: 12, right: 12), child: prefix),
            ],
            Expanded(
              child: TextField(
                controller: controller,
                obscureText: obscureText,
                readOnly: readOnly,
                keyboardType: keyboardType,
                onTap: readOnly ? onTap : null,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0xFF9AA7B6)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                ),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}
