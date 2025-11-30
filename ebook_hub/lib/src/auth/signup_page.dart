import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:go_router/go_router.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _reg = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  String? _validateEmail(String? v) {
    if (v == null || v.isEmpty) return 'Email required';
    if (!v.endsWith('@juniv.edu')) return 'Use your @juniv.edu email';
    return null;
  }

  String? _validateReg(String? v) {
    if (v == null || v.isEmpty) return 'Registration number required';
    final ok = RegExp(r'^[A-Za-z0-9\-]+$').hasMatch(v);
    return ok ? null : 'Invalid format';
  }

  String? _validatePass(String? v) {
    if (v == null || v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text,
      );
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'email': _email.text.trim(),
        'registrationNumber': _reg.text.trim(),
        'displayName': '',
        'photoUrl': '',
        'department': '',
        'year': '',
        'sem': '',
        'rentalsActiveCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) context.go('/home');
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Signup failed')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _LabeledField(
                    label: 'University email',
                    controller: _email,
                    validator: _validateEmail,
                  ),
                  _LabeledField(
                    label: 'Registration number',
                    controller: _reg,
                    validator: _validateReg,
                  ),
                  _LabeledField(
                    label: 'Password',
                    controller: _pass,
                    validator: _validatePass,
                    obscure: true,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const CircularProgressIndicator()
                          : const Text('Sign up'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscure;
  const _LabeledField({
    required this.label,
    required this.controller,
    this.validator,
    this.obscure = false,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
