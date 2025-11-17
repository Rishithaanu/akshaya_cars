import 'package:flutter/material.dart';
import '../common/custom_textfield.dart';
import '../common/custom_button.dart';
import 'auth_controller.dart';

class SignUpScreen extends StatelessWidget {
  final AuthController controller;
  SignUpScreen({required this.controller, super.key});

  final TextEditingController nameC = TextEditingController();
  final TextEditingController emailC = TextEditingController();
  final TextEditingController passC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          CustomTextField(hint: 'Full name', controller: nameC),
          const SizedBox(height: 12),
          CustomTextField(hint: 'Email', controller: emailC),
          const SizedBox(height: 12),
          CustomTextField(hint: 'Password', controller: passC, obscure: true),
          const SizedBox(height: 20),
          CustomButton(label: 'Create account', onPressed: () async {
            try {
              final uid = await controller.signUp(nameC.text.trim(), emailC.text.trim(), passC.text.trim());
              if (uid != null) Navigator.pop(context);
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
            }
          })
        ]),
      ),
    );
  }
}
