import 'package:flutter/material.dart';
import 'package:solar_radian/features/user/widgets/navigation_drawer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      drawer: const UserNavigationDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionImage('assets/images/about.jpg', height: 180),

            const SizedBox(height: 12),
            _sectionTitle('About Us'),

            _sectionText(
              "Solar Radian is a premier renewable energy company specializing in solar rooftop solutions for residential properties, housing societies, and commercial and industrial clients. "
              "Backed by a team of seasoned professionals with extensive experience in the renewable energy sector, we are committed to advancing the solar energy industry.\n\n"
              "Founded with a vision for a greener future, Solar Radian believes in the transformative power of renewable energy to shape India’s bright future. "
              "Our mission is to be a leading, innovative, and quality-focused solar energy company, offering sustainable solutions to meet diverse energy needs. "
              "We handle projects for both individual clients and large corporations, with the goal of becoming one of India’s top five solar rooftop companies.\n\n"
              "Our designs expertly blend rooftop solar solutions with the aesthetic appeal of your property, enhancing both style and functionality. "
              "We revolutionize residential solar by providing distinctive structures that set new standards, empowering homeowners to make smarter, more stylish, and sustainable choices, "
              "ultimately achieving energy independence.",
            ),

            const SizedBox(height: 20),
            _sectionTitle('Why Choose Us'),
            _bulletList([
              "Experienced and Qualified Team: Skilled professionals ensuring top-notch service.",
              "Complimentary Services: Free site survey, system design, and financial analysis to support your solar investment.",
              "Efficient Installation: Quick and hassle-free installation process.",
              "Long-Term Assurance: 25-year power warranty on solar panels.",
              "Comprehensive After-Sales Support: Ongoing service and support.",
            ]),

            const SizedBox(height: 20),
            _sectionText(
              "At Solar Radian, we simplify the solar journey by offering competitive pricing and ensuring you interact only with us and our vetted installers. "
              "We make purchasing solar solutions straightforward with easy financing options and convenient loan servicing. "
              "Our dedication to high quality guarantees you receive the best solar solutions available, along with lifetime support for your peace of mind.",
            ),

            const SizedBox(height: 24),
            _sectionTitle('Our Mission'),
            _sectionText(
              "Our mission at Solar Radian is to deliver exceptional products and services to our clients while advancing the solar energy industry. "
              "We strive to make clean and reliable energy available to all.",
            ),

            const SizedBox(height: 24),
            _sectionTitle('Our Vision'),
            _sectionText(
              "We aim to establish ourselves as a distinguished leader in the solar energy industry. "
              "Our vision is to create a lasting legacy of growth and innovation for the future.",
            ),

            const SizedBox(height: 24),
            _sectionTitle('Our Values'),
            _sectionText(
              "Our core values of integrity, accountability, teamwork, innovation, and partnership drive our mission to expand the solar industry globally.",
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _sectionImage(String path, {double height = 200}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          path,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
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
