import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

Future<void> logout(BuildContext context) async {
  await FirebaseAuth.instance.signOut();
  context.go('/login'); // or '/gate' if you're using AuthGate
}

Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Logout'),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout')),
      ],
    ),
  );
  if (confirmed == true) {
    await logout(context);
  }
}
