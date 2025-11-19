import 'package:flutter/material.dart';

class AboutAppCard extends StatelessWidget {
  const AboutAppCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('About This App'),
        subtitle: Text('Learn how this app empowers you with solar energy.'),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
