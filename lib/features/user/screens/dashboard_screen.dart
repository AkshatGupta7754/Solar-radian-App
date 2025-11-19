import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';

import '../widgets/user_header.dart';
import '../widgets/navigation_drawer.dart';
import '../widgets/progress_card.dart';
import '../widgets/about_app_card.dart';
import '../widgets/rooftop_solar_card.dart';
import '../widgets/blog_preview_card.dart';
import '../widgets/contact_mini_card.dart';
import '../widgets/testimonial_card.dart';
import 'package:solar_radian/core/config/app_routes.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<AuthProvider>().user?.name ?? 'Guest';

    return Scaffold(
      drawer: const UserNavigationDrawer(),
      appBar: AppBar(
        title: const Text("Home"),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 Dynamic Header
            UserHeader(userName: userName),
            const SizedBox(height: 16),

            // 🌟 Why Choose Us
            const Text(
              "Why Choose Us",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [
                  WhyChooseUsItem(
                    icon: Icons.verified_user,
                    label: "Experienced Team",
                  ),
                  WhyChooseUsItem(
                    icon: Icons.bolt,
                    label: "Efficient Installation",
                  ),
                  WhyChooseUsItem(
                    icon: Icons.shield_moon,
                    label: "25-year Warranty",
                  ),
                  WhyChooseUsItem(
                    icon: Icons.handshake,
                    label: "After-Sales Support",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 🟦 Regular Vertical Cards
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.rooftopSolar),
              child: const RooftopSolarCard(),
            ),
            const SizedBox(height: 16),

            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.blog),
              child: const BlogPreviewCard(),
            ),
            const SizedBox(height: 24),

            // 🌞 Solar Finance Banner
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.solarFinance),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/bankloan.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color.fromARGB(150, 0, 0, 0),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    left: 16,
                    child: Row(
                      children: [
                        Text(
                          "Learn more",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ⭐ Testimonials Section
            Text(
              "What Our Customers Say",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const TestimonialCarousel(),
            const SizedBox(height: 24),

            InkWell(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.projectProgress),
              child: const ProgressCard(),
            ),
            const SizedBox(height: 16),

            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.contact),
              child: const ContactMiniCard(),
            ),
            const SizedBox(height: 32),

            // 🔲 Grid-based Square Cards
            Text(
              "Explore More",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _SquareTile(
                  icon: Icons.sunny,
                  label: "PM Surya Ghar",
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.pmSuryaGhar),
                ),
                _SquareTile(
                  icon: Icons.policy,
                  label: "Delhi Policy",
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.delhiPolicy),
                ),
                _SquareTile(
                  icon: Icons.group_add,
                  label: "Become a Partner",
                  onTap: () => Navigator.pushNamed(context, AppRoutes.partner),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 📱 About App Section
            Text(
              "About this App",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.about),
              child: const AboutAppCard(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class WhyChooseUsItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const WhyChooseUsItem({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: Colors.blueAccent),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// 🔁 Testimonial Carousel
class TestimonialCarousel extends StatefulWidget {
  const TestimonialCarousel({super.key});

  @override
  State<TestimonialCarousel> createState() => _TestimonialCarouselState();
}

class _TestimonialCarouselState extends State<TestimonialCarousel> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  late final Timer _timer;

  final List<Widget> _testimonials = const [
    TestimonialCard(
      name: "Laxmi Maher",
      occupation: "Fashion Designer",
      message:
          "The solar panel installation on our terrace has been a great decision. The team provided excellent support throughout the process. It's working efficiently and helps us cut down our monthly power expenses. Thank you for making our home energy independent!",
      imageAsset: "assets/images/testimonial02.png",
    ),
    TestimonialCard(
      name: "Sikha Gupta",
      occupation: "Chartered Accountant",
      message:
          "I'm very happy with the solar system installed on my rooftop. The installation was quick, and the team was highly professional. Now I'm saving on my electricity bills and contributing to a greener future. Highly recommended for anyone looking to go solar!",
      imageAsset: "assets/images/testimonial03.jpeg",
    ),
    TestimonialCard(
      name: "Dr. Ashish Jaiswal",
      occupation: "Neurosurgeon",
      message:
          "We are extremely satisfied with our solar panel system. The quality of work and after-service has been top-notch. The panels are giving great output, and we're proud to be using clean energy at home. Great experience overall!",
      imageAsset: "assets/images/testimonial01.jpeg",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_controller.hasClients) {
        _currentPage = (_currentPage + 1) % _testimonials.length;
        _controller.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: PageView(controller: _controller, children: _testimonials),
    );
  }
}

// 🔲 Square Card Tile Widget
class _SquareTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SquareTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 110,
          height: 110,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: Theme.of(context).primaryColor),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
