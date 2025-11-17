import 'package:flutter/material.dart';

class OtpScreen extends StatelessWidget {
  final String phone;
  const OtpScreen({required this.phone, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OTP')),
      body: Center(child: Text('Send OTP to $phone')),
    );
  }
}
