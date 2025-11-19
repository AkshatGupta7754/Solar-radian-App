import 'package:flutter/material.dart';

class PmSuryaGharCard extends StatelessWidget {
  const PmSuryaGharCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.light_mode_outlined),
        title: Text('PM Surya Ghar Yojana'),
        subtitle: Text('Get benefits from the government scheme.'),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
