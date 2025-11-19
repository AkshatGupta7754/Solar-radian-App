import 'package:flutter/material.dart';
import 'package:solar_radian/features/user/widgets/navigation_drawer.dart'; // ✅ Imported

class DelhiPolicyScreen extends StatelessWidget {
  const DelhiPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Delhi Solar Policy 2023")),
      drawer: const UserNavigationDrawer(), // ✅ Added drawer support
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset("assets/images/about.jpg"),
            const SizedBox(height: 20),

            const Text(
              "Delhi Solar Energy Policy 2023 Highlights",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            const Text(
              "The Delhi Solar Energy Policy 2023, notified in March 2024, aims to drastically expand Delhi’s solar power capacity.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),

            const Text(
              "Objective:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const BulletPoint(text: "750 MW of rooftop solar within Delhi"),
            const BulletPoint(text: "3,750 MW of utility-scale solar"),

            const SizedBox(height: 20),
            const Text(
              "Key Features Introduced",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const BulletPoint(
              text:
                  "Hybrid RESCO Model: Developers lease rooftops and sell electricity directly to DISCOMs through PPAs. Consumers sign net-metering agreements.",
            ),
            const BulletPoint(
              text:
                  "Community Solar: Consumers without rooftops can become partial owners of solar systems installed at third-party locations within the same DISCOM territory.",
            ),
            const BulletPoint(
              text:
                  "Peer-to-Peer (P2P) Trading: Consumers can buy solar electricity from other prosumers using a digital P2P trading platform in real-time.",
            ),
            const BulletPoint(
              text:
                  "Delhi Solar Cell: A dedicated cell under EE&REM to support and monitor policy execution.",
            ),
            const BulletPoint(
              text:
                  "Apex Committee: Led by the Hon’ble Minister of Power, GNCTD, to oversee implementation progress quarterly or as needed.",
            ),

            const SizedBox(height: 20),
            const Text(
              "Economic Incentives for Consumers",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const BulletPoint(
              text:
                  "State Capital Subsidy: ₹2,000 per kW, up to ₹10,000 per consumer (passed via electricity bill after commissioning).",
            ),
            const BulletPoint(
              text:
                  "Recent Update: Delhi Govt announced an increase to ₹10,000/kW for up to 3kW systems, aligned with the PM Suryaghar Scheme.",
            ),

            const SizedBox(height: 20),
            const Text(
              "Generation-Based Incentive (GBI):",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Table(
              border: TableBorder.all(color: Colors.grey),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: const [
                TableRow(
                  decoration: BoxDecoration(color: Color(0xFFE0E0E0)),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "Type of Consumer",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "Monthly GBI (₹/kWh)",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Residential (Up to 3 kW)"),
                    ),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("₹3")),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Residential (3–10 kW)"),
                    ),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("₹2")),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Group Housing / RWAs (up to 500 kW)"),
                    ),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("₹2")),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Commercial & Industrial (First 200 MW)"),
                    ),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("₹1")),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Text(
              "Additional Benefits",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const BulletPoint(
              text:
                  "No Inspection Requirement: Solar plants up to 500 KVA are exempt from Electrical Inspector approval, as per Ministry of Power (16.05.2016).",
            ),
            const BulletPoint(
              text:
                  "Government Installations: Solar systems on government buildings to be managed by IPGCL, a Delhi Government Undertaking.",
            ),

            const SizedBox(height: 20),
            const Text(
              "With these reforms and benefits, Delhi continues to position itself as a solar-forward capital, enabling residents and industries to contribute actively to a greener and more energy-secure future.",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// ✅ Custom widget for clean bullet point formatting
class BulletPoint extends StatelessWidget {
  final String text;
  const BulletPoint({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 16)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
