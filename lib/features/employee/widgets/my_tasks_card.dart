import 'package:flutter/material.dart';

class MyTasksCard extends StatelessWidget {
  const MyTasksCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: const Text("My Tasks"),
        subtitle: const Text("3 tasks due today"),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.pushNamed(context, '/employee/tasks');
        },
      ),
    );
  }
}
