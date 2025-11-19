import 'package:flutter/material.dart';
import 'package:solar_radian/features/user/widgets/navigation_drawer.dart';

class PMSuryaGharScreen extends StatelessWidget {
  const PMSuryaGharScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PM Surya Ghar')),
      drawer: const UserNavigationDrawer(), // Use your drawer here
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset('assets/images/about.jpg'),
            ),
            const SizedBox(height: 20),
            const Text(
              'PM – Surya Ghar: Muft Bijli Yojana',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Launched on 29th February 2024 by the Ministry of New and Renewable Energy (MNRE), '
              'the PM Surya Ghar: Muft Bijli Yojana aims to empower 1 crore households by enabling them to install rooftop solar '
              'and receive up to 300 units/month of free electricity. The scheme has an outlay of ₹75,021 crore and runs until FY 2026-27.\n\n'
              'Key Objectives:\n'
              '- Install 1 crore rooftop solar systems in the residential sector.\n'
              '- Provide free/low-cost electricity up to 300 units/month.\n'
              '- Generate 1,000 billion units of renewable electricity and reduce 720 million tons of CO₂eq over 25 years.\n'
              '- Develop a comprehensive ecosystem including vendors, O&M, and regulatory support.\n'
              '- Generate local employment and enhance energy security.\n'
              '- Achieve 30 GW rooftop solar capacity under India\'s NDCs by 2026-27.\n\n'
              'Subsidy Structure:\n'
              '- First 2 kWp: ₹30,000/kWp\n'
              '- Next 1 kWp: ₹18,000/kWp\n'
              '- Beyond 3 kWp: No CFA\n'
              '- GHS/RWA: ₹18,000/kWp for common facilities (up to 500 kWp)\n\n'
              'Example Calculations:\n'
              '- 1.5 kW → ₹30,000 × 1.5 = ₹45,000\n'
              '- 2.5 kW → ₹30,000 × 2 + ₹18,000 × 0.5 = ₹69,000\n'
              '- 6 kW → ₹30,000 × 2 + ₹18,000 × 1 = ₹78,000\n'
              '- RWA (100 kW, 20 homes) → ₹18,000 × 60 = ₹10,80,000\n\n'
              'Application Steps:\n'
              '1. Register on the PM Suryaghar Portal\n'
              '2. Choose a vendor or apply yourself.\n'
              '3. Submit application details – discom, consumer number, etc.\n'
              '4. Get feasibility approval and submit bank details.\n'
              '5. Vendor installs system; DISCOM inspects and certifies.\n'
              '6. Request and receive subsidy through the portal.',
              style: TextStyle(fontSize: 16, height: 1.5),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
