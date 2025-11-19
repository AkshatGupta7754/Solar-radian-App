import 'package:flutter/material.dart';

class UserHeader extends StatelessWidget {
  final String userName;
  final String? profileImageUrl;

  const UserHeader({super.key, required this.userName, this.profileImageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      color: Colors.teal,
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            backgroundImage: profileImageUrl != null
                ? NetworkImage(profileImageUrl!)
                : null,
            child: profileImageUrl == null
                ? const Icon(Icons.person, size: 40, color: Colors.teal)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Welcome, $userName!',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
