import 'package:flutter/material.dart';

class PartnerLogosCard extends StatelessWidget {
  const PartnerLogosCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.group_add, color: Colors.green),
        title: const Text(
          'Become a Partner',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: const Text(
          'Join the green revolution and shape the future of sustainable energy with us.',
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.pushNamed(
            context,
            '/user/partner',
          ); // Update route if needed
        },
      ),
    );
  }
}
