import 'package:flutter/material.dart';
import 'blog_detail_screen.dart';

class BlogScreen extends StatelessWidget {
  BlogScreen({Key? key}) : super(key: key);

  final List<Blog> blogs = [
    Blog(
      id: 1,
      title: "How Rooftop Solar Works: A Simple Guide for Homeowners",
      imagePath: "assets/images/solar.jpg",
      shortDescription:
          "A rooftop solar system is a setup where solar panels are installed on the roof of your home to capture sunlight and convert it into electricity.",
      fullContent:
          "", // Not used in detail screen since we use widget content instead
    ),
    Blog(
      id: 2,
      title: "On-Grid vs Off-Grid: What’s Right for You in Delhi/UP?",
      imagePath: "assets/images/about.jpg",
      shortDescription:
          "Many homeowners and businesses are exploring solar options. One of the most common questions is about on-grid vs off-grid systems.",
      fullContent: "",
    ),
    Blog(
      id: 3,
      title: "What Is Net Metering and How Can It Save You Money in 2025?",
      imagePath: "assets/images/commercial_industrial.jpg",
      shortDescription:
          "“Net metering” lets you earn credits for extra solar power your home generates. Learn how it works and why it matters.",
      fullContent: "",
    ),
    Blog(
      id: 4,
      title: "Solar for Apartments and Societies: Is It Possible?",
      imagePath: "assets/images/commercial_industrial.jpg",
      shortDescription:
          "Most people think of solar only for houses. But apartments and societies can go solar too. Here’s how.",
      fullContent: "",
    ),
    Blog(
      id: 5,
      title: "How Much Roof Space Do You Need for a Solar System?",
      imagePath: "assets/images/about.jpg",
      shortDescription:
          "Thinking of installing rooftop solar? One of the first things to check is how much usable space your roof has.",
      fullContent: "",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Solar Blogs")),
      body: ListView.builder(
        itemCount: blogs.length,
        itemBuilder: (context, index) {
          final blog = blogs[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                blog.imagePath,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              blog.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              blog.shortDescription,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BlogDetailScreen(blogId: blog.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class Blog {
  final int id;
  final String title;
  final String imagePath;
  final String shortDescription;
  final String fullContent;

  Blog({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.shortDescription,
    required this.fullContent,
  });
}
