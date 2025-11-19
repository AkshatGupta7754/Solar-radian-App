import 'package:flutter/material.dart';

class DelhiPolicyTile extends StatelessWidget {
  const DelhiPolicyTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.policy_outlined),
        title: Text('Delhi Solar Policy'),
        subtitle: Text('Know the latest policies and incentives.'),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
