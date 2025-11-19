import 'package:flutter/material.dart';

class ContactMiniCard extends StatelessWidget {
  const ContactMiniCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.contact_mail_outlined),
        title: Text('Contact Us'),
        subtitle: Text('Have questions? Reach out to us.'),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
