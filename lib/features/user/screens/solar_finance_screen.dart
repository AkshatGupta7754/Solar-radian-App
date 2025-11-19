import 'package:flutter/material.dart';

class SolarFinanceScreen extends StatelessWidget {
  const SolarFinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solar Finance Options')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🌞 Banner Image with Gradient & Learn More
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 180,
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
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.5),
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
                    Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 🏷️ Heading
          const Text(
            'Easy Financing to Make Solar Affordable for You',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          const Text(
            'Solar Radian offers quick and easy solar loans with tenures from 3 months to 3 years. With our trusted lending partners, enjoy fast approvals, zero hassle, and big savings on your electricity bills.',
            style: TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 20),

          // 📌 Bullet Points
          const Text(
            '• 0 cost EMI option for up to 6 months\n'
            '• Flexible loan tenures: 3 months to 3 years\n'
            '• Fully digital process with approvals in just 48 hours',
            style: TextStyle(fontSize: 15),
          ),

          const SizedBox(height: 24),

          // 📸 Bar Graph Style Comparison Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/SolarFinanceScreen.png',
              fit: BoxFit.cover,
              height: 200,
              width: double.infinity,
            ),
          ),

          const SizedBox(height: 32),

          // 💡 Section Title
          const Text(
            'Solar Loans That Work For You',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // 🧱 Grid of Features
          GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3 / 2,
            children: const [
              _GridCard(
                title: 'Hassle Free\nQuick Approvals',
                icon: Icons.flash_on,
                bgColor: Color(0xFFE1F5FE), // Light Blue
              ),
              _GridCard(
                title: 'Most Affordable\nFinancing Options',
                icon: Icons.attach_money,
                bgColor: Color(0xFFE8F5E9), // Light Green
              ),
              _GridCard(
                title: 'Collateral Free\nLoan',
                icon: Icons.lock_open,
                bgColor: Color(0xFFFFF3E0), // Light Orange
              ),
              _GridCard(
                title: 'Little To No\nDown Payment Needed',
                icon: Icons.money_off,
                bgColor: Color(0xFFF3E5F5), // Light Purple
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// 🧱 Grid Feature Card Widget
class _GridCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color bgColor;

  const _GridCard({
    required this.title,
    required this.icon,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.black54),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
