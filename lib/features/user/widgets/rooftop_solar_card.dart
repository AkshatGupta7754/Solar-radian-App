import 'package:flutter/material.dart';

class RooftopSolarCard extends StatelessWidget {
  const RooftopSolarCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.wb_sunny_outlined),
        title: Text('Rooftop Solar'),
        subtitle: Text('Explore how rooftop solar can save you money.'),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
