import 'package:flutter/material.dart';

class SupportCard extends StatelessWidget {
  final String supportEmail;
  final String supportPhone;
  final VoidCallback? onEmailTap;
  final VoidCallback? onPhoneTap;

  const SupportCard({
    super.key,
    required this.supportEmail,
    required this.supportPhone,
    this.onEmailTap,
    this.onPhoneTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Support',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onEmailTap,
              child: Row(
                children: [
                  const Icon(Icons.email, color: Colors.teal),
                  const SizedBox(width: 8),
                  Text(
                    supportEmail,
                    style: const TextStyle(
                      color: Colors.blueAccent,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onPhoneTap,
              child: Row(
                children: [
                  const Icon(Icons.phone, color: Colors.teal),
                  const SizedBox(width: 8),
                  Text(
                    supportPhone,
                    style: const TextStyle(
                      color: Colors.blueAccent,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
