import 'package:flutter/material.dart';
import 'package:solar_radian/features/user/widgets/navigation_drawer.dart';

class RooftopSolarScreen extends StatelessWidget {
  const RooftopSolarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rooftop Solar')),
      drawer: const UserNavigationDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionImage('assets/images/residential.jpg'),
            _sectionTitle('Rooftop Solar'),
            _sectionText(
              "The sun shines tirelessly throughout the day, providing a vast source of energy. Imagine harnessing this abundant power to energize your residential and commercial spaces year-round..."
              "\n\nTransitioning to a solar rooftop system enables you to tap into the sun's power and enjoy clean, uninterrupted electricity at a significantly reduced cost..."
              "\n\nSolar panels, consisting of photovoltaic (PV) cells, convert light into electrical energy..."
              "\n\nMany states in India have robust policies supporting residential solar rooftops..."
              "\n\nThrough net metering, excess solar power produced during the day can be credited back to your electricity bill...",
            ),

            const SizedBox(height: 20),

            _sectionTitle('Benefits of Rooftop Solar Energy'),
            _bulletList([
              "Electricity Bill Savings: Significant reductions in monthly energy expenses.",
              "Longevity: Solar power systems have a lifespan exceeding 25 years.",
              "Quick Return on Investment: Typical payback period ranges from 3–4 years.",
              "Energy Independence: Overcome rising electricity tariffs.",
              "Eco-Friendly: Lower your carbon footprint.",
              "Low Maintenance: No moving parts, minimal upkeep.",
              "Adaptable Design: Easily expandable for future energy needs.",
            ]),

            const SizedBox(height: 20),

            _sectionTitle('Key Considerations for Installing Rooftop Solar'),
            _subsectionTitle('Before Installation:'),
            _bulletList([
              "Ensure good sun exposure on your roof.",
              "Get a professional site assessment.",
              "Understand costs, savings, and benefits.",
              "Review warranties and guarantees.",
              "Choose qualified installers and quality components.",
              "Use durable mounting structures.",
              "Review permits and agreements with your installer.",
            ]),

            _subsectionTitle('During Installation:'),
            _bulletList([
              "Ensure easy access for materials and workers.",
              "Check material documentation.",
              "Follow safety and quality protocols.",
              "Ensure proper cable management and grounding.",
              "Secure all panels and hardware properly.",
            ]),

            _subsectionTitle('Post Installation:'),
            _bulletList([
              "Collect all test reports and certificates.",
              "Clean panels regularly for efficiency.",
              "Avoid placing objects on panels.",
              "Supervise the solar area around children.",
            ]),

            const SizedBox(height: 30),

            _sectionTitle('Rooftop Solar Solutions'),

            _sectionImage('assets/images/residential.jpg'),
            _subsectionTitle('Residential Rooftop Solar'),
            _bulletList([
              "Lower electricity bills.",
              "Eco-friendly power generation.",
              "Minimal maintenance.",
              "Net metering options.",
              "Increased property value.",
              "Government rebates available.",
            ]),

            _sectionImage('assets/images/housingsocieties.jpg'),
            _subsectionTitle('Solar Rooftop in Housing Societies'),
            _bulletList([
              "Collective cost savings.",
              "Improved sustainability and lower carbon footprint.",
              "Community energy independence.",
              "Government incentives apply.",
              "Greater property appeal.",
            ]),

            _sectionImage('assets/images/commercial_industrial.jpg'),
            _subsectionTitle('Solar Rooftop for Commercial & Industrial'),
            _bulletList([
              "Reduce operational costs.",
              "Increase energy reliability.",
              "Meet environmental regulations.",
              "Attractive ROI and long-term savings.",
              "Tax depreciation benefits.",
              "Scalable for future growth.",
            ]),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionImage(String path) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(path, fit: BoxFit.cover),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _subsectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _sectionText(String content) {
    return Text(
      content,
      style: const TextStyle(fontSize: 16, height: 1.5),
      textAlign: TextAlign.justify,
    );
  }

  Widget _bulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontSize: 16)),
                  Expanded(
                    child: Text(item, style: const TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
