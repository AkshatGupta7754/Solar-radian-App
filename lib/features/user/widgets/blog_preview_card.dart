import 'package:flutter/material.dart';

class BlogPreviewCard extends StatelessWidget {
  const BlogPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.article_outlined),
        title: Text('Latest from the Blog'),
        subtitle: Text('Read insightful articles and updates.'),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
