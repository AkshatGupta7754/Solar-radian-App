import 'package:flutter/material.dart';

class BlogDetailScreen extends StatelessWidget {
  final int blogId;

  const BlogDetailScreen({Key? key, required this.blogId}) : super(key: key);

  Widget sectionTitle(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12.0),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
    ),
  );

  Widget paragraph(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6.0),
    child: Text(text, style: const TextStyle(fontSize: 16, height: 1.5)),
  );

  Widget bulletPoint(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "• ",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
        ),
      ],
    ),
  );

  Widget numberedPoint(int index, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$index. ",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
        ),
      ],
    ),
  );

  Widget buildTable(List<String> headers, List<List<String>> rows) {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade400),
      columnWidths: {
        for (var i = 0; i < headers.length; i++) i: FlexColumnWidth(),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade300),
          children: headers
              .map(
                (header) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    header,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        ...rows.map((row) {
          return TableRow(
            children: row
                .map(
                  (cell) => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(cell, style: const TextStyle(fontSize: 16)),
                  ),
                )
                .toList(),
          );
        }),
      ],
    );
  }

  Widget blogContentById(int id) {
    switch (id) {
      case 1:
        return blog1();
      case 2:
        return blog2();
      case 3:
        return blog3();
      case 4:
        return blog4();
      case 5:
        return blog5();
      default:
        return const Center(child: Text("Blog content not found"));
    }
  }

  Widget blog1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle("How Rooftop Solar Works: A Simple Guide for Homeowners"),
        paragraph(
          "A rooftop solar system is a setup where solar panels are installed on the roof of your home to capture sunlight and convert it into electricity. This electricity powers your appliances, lights, fans, air conditioners, and more.",
        ),
        paragraph(
          "You can think of it as generating your own electricity — clean, green, and free from the sun.",
        ),
        sectionTitle("Key Components of a Rooftop Solar System"),
        bulletPoint(
          "Solar Panels – Capture sunlight and convert it into DC electricity.",
        ),
        bulletPoint(
          "Inverter – Converts DC power into AC electricity, which your home uses.",
        ),
        bulletPoint(
          "Net Meter – Measures both electricity generated and consumed.",
        ),
        bulletPoint("Mounting Structure – Holds panels at the correct angle."),
        bulletPoint(
          "Wiring & Safety Equipment – Ensures safe electrical connections.",
        ),
        sectionTitle("How It Works – Step-by-Step"),
        numberedPoint(1, "Sunlight hits the solar panels."),
        numberedPoint(2, "Panels convert sunlight into DC electricity."),
        numberedPoint(3, "Inverter changes DC to AC electricity."),
        numberedPoint(4, "Your home uses the solar electricity first."),
        numberedPoint(5, "Extra power goes to the grid (via net metering)."),
        numberedPoint(6, "At night, you draw power from the grid."),
        sectionTitle("What Is Net Metering?"),
        paragraph(
          "Net metering is a billing system that credits you for excess electricity sent to the grid.",
        ),
        paragraph(
          "Example: If you use 300 units but export 200 units, you pay for just 100 units. Sometimes your bill may be zero.",
        ),
        sectionTitle("Is Rooftop Solar Right for You?"),
        bulletPoint("Do you have 500–1000 sq. ft. of shade-free roof?"),
        bulletPoint("Are your electricity bills above ₹2,000?"),
        bulletPoint("Want to reduce your carbon footprint?"),
        paragraph(
          "If yes, rooftop solar could be a great long-term investment.",
        ),
        sectionTitle("Benefits of Rooftop Solar"),
        bulletPoint("Save up to 90% on electricity bills"),
        bulletPoint("25+ years panel life"),
        bulletPoint("Increases property value"),
        bulletPoint("Low maintenance"),
        bulletPoint("Government subsidies up to 40%"),
        sectionTitle("How to Get Started with Solar Radian"),
        bulletPoint("Free site survey & feasibility check"),
        bulletPoint("Custom system design"),
        bulletPoint("Subsidy application support"),
        bulletPoint("Installation & maintenance"),
        paragraph("📞 Contact us for a free consultation!"),
      ],
    );
  }

  Widget blog2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle("On-Grid vs Off-Grid: What’s Right for You in Delhi/UP?"),
        paragraph(
          "Many homeowners and businesses are exploring solar options. One of the most common questions is about on-grid vs off-grid systems.",
        ),
        paragraph("Should you go on-grid or off-grid? Let's break it down."),
        sectionTitle("What Is an On-Grid Solar System?"),
        paragraph(
          "Also called grid-tied, it’s connected to the electricity grid.",
        ),
        bulletPoint("You use solar power first."),
        bulletPoint("Excess goes to the grid (via net metering)."),
        bulletPoint("If solar is insufficient, you draw from the grid."),
        paragraph("Benefits:"),
        bulletPoint("Lower initial cost (no batteries)"),
        bulletPoint("Net metering saves up to 90%"),
        bulletPoint("Best for cities like Delhi, Noida, Lucknow"),
        paragraph("Limitations:"),
        bulletPoint("Doesn’t work during power cuts (unless hybrid)"),
        sectionTitle("What Is an Off-Grid Solar System?"),
        paragraph("Independent from the grid."),
        bulletPoint("Stores power in batteries."),
        bulletPoint("Ideal for rural or remote areas."),
        paragraph("Benefits:"),
        bulletPoint("Works during outages"),
        bulletPoint("No electricity bills"),
        paragraph("Limitations:"),
        bulletPoint("Higher cost (batteries)"),
        bulletPoint("Maintenance needed"),
        sectionTitle("Quick Comparison"),
        buildTable(
          ["Feature", "On-Grid", "Off-Grid"],
          [
            ["Grid Connection", "Yes", "No"],
            ["Works During Outage", "No (unless hybrid)", "Yes"],
            ["Batteries Required", "No", "Yes"],
            ["Net Metering", "Available", "No"],
            ["Cost", "Lower", "Higher"],
          ],
        ),
        sectionTitle("What’s Best for Delhi/UP?"),
        bulletPoint("Go On-Grid if power is reliable and you want subsidies."),
        bulletPoint("Go Off-Grid if you face frequent outages."),
        bulletPoint("Hybrid systems offer both benefits."),
        paragraph("📞 Contact Solar Radian for a free consultation."),
      ],
    );
  }

  Widget blog3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(
          "What Is Net Metering and How Can It Save You Money in 2025?",
        ),
        paragraph(
          "Net metering lets you export excess solar energy to the grid and receive credits on your electricity bill.",
        ),
        sectionTitle("How It Works"),
        numberedPoint(1, "Solar panels generate power."),
        numberedPoint(2, "You use what you need."),
        numberedPoint(3, "Extra power is sent to the grid."),
        numberedPoint(
          4,
          "Net meter calculates both units imported and exported.",
        ),
        numberedPoint(5, "You're billed only for the net usage."),
        paragraph("Example:"),
        bulletPoint("Solar produces 400 units"),
        bulletPoint("You use 300 units"),
        bulletPoint("100 units exported"),
        bulletPoint("You import 50 units at night"),
        bulletPoint("Net: 50 (imported) – 100 (exported) = –50"),
        paragraph("You get credit for next bill."),
        sectionTitle("Benefits of Net Metering"),
        bulletPoint("Lower electricity bills"),
        bulletPoint("Faster payback on solar investment"),
        bulletPoint("Encourages green energy use"),
        sectionTitle("Eligibility and Application"),
        bulletPoint("Must have an on-grid solar system"),
        bulletPoint("Apply through your DISCOM (e.g. BSES, UPCL)"),
        bulletPoint("Solar Radian offers help with paperwork"),
        paragraph("📞 Contact us for assistance."),
      ],
    );
  }

  Widget blog4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle("Solar for Apartments and Societies: Is It Possible?"),
        paragraph(
          "Most people think of solar only for individual homes, but apartment complexes and societies can also benefit.",
        ),
        sectionTitle("Challenges"),
        bulletPoint("Multiple owners with different electricity meters"),
        bulletPoint("Limited rooftop space"),
        bulletPoint("Need for group net metering or virtual net metering"),
        sectionTitle("Solutions"),
        bulletPoint("Community solar installations"),
        bulletPoint("Shared solar plants for common areas"),
        bulletPoint("Government schemes supporting group net metering"),
        sectionTitle("Benefits"),
        bulletPoint("Reduced electricity bills for common areas"),
        bulletPoint("Option to share benefits with flats"),
        bulletPoint("Better sustainability profile for your society"),
        sectionTitle("How Solar Radian Can Help"),
        bulletPoint("Site assessment & feasibility"),
        bulletPoint("Group net metering application support"),
        bulletPoint("Turnkey installation & maintenance"),
        paragraph("📞 Contact us to discuss your apartment solar options."),
      ],
    );
  }

  Widget blog5() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle("How Much Roof Space Do You Need for a Solar System?"),
        paragraph(
          "If you're thinking of installing solar panels on your rooftop, one of the first questions that comes to mind is:\n\n"
          "“Do I have enough space on my roof?”\n\n"
          "The good news is that you probably do—especially if you're in Delhi or Uttar Pradesh, where rooftops are often spacious. In this blog, we’ll explain how much area is required per kilowatt (kW) of solar, what factors affect it, and how to estimate your own rooftop potential.",
        ),
        sectionTitle("Quick Answer: How Much Space Per kW?"),
        bulletPoint(
          "On average, you need 80–100 square feet of shadow-free rooftop area to install 1 kilowatt (kW) of solar panels.",
        ),
        bulletPoint("So:"),
        bulletPoint("1 kW = 80–100 sq. ft."),
        bulletPoint("3 kW = 240–300 sq. ft."),
        bulletPoint("5 kW = 400–500 sq. ft."),
        bulletPoint("10 kW = 800–1,000 sq. ft."),
        paragraph(
          "This is for a standard rooftop solar system using monocrystalline or polycrystalline panels (which are most common in India).",
        ),
        sectionTitle("How to Estimate Your Own Roof Space Needs"),
        bulletPoint("Check Your Monthly Electricity Bill"),
        paragraph(
          "If you use around 300 units/month, you may need a 2.5–3 kW system.\n"
          "For 500–600 units/month, a 5 kW system is more suitable.",
        ),
        bulletPoint("Multiply by Roof Area Per kW"),
        paragraph("Example: For 3 kW → 3 × 100 = 300 sq. ft."),
        bulletPoint("Factor in Space Wastage"),
        paragraph(
          "Not all of your roof is usable due to:\n"
          "- Water tanks, AC units\n"
          "- Shade from nearby buildings or trees\n"
          "- Orientation and layout\n"
          "It’s safe to assume about 75% of roof area is usable.",
        ),
        sectionTitle("Rooftop Area vs. Type of Mounting"),
        buildTable(
          ["Mounting Type", "Area Needed per kW", "Notes"],
          [
            [
              "Flat RCC Roof",
              "90–100 sq. ft.",
              "Most common in Delhi/UP apartments/homes",
            ],
            [
              "Metal Sheet Roof",
              "70–90 sq. ft.",
              "Used in factories and commercial sites",
            ],
            ["Tilted South Roof", "80–90 sq. ft.", "Naturally optimised"],
          ],
        ),
        sectionTitle("What If My Roof Is Small?"),
        bulletPoint("Use high-efficiency panels (e.g., mono PERC or bifacial)"),
        bulletPoint("Install a smaller system that still reduces your bill"),
        bulletPoint("Try elevated structure to use space underneath"),
        bulletPoint("Combine with battery backup for better usage"),
        sectionTitle("Example from Delhi/UP"),
        paragraph(
          "In a typical Delhi NCR apartment building:\n"
          "A common rooftop of ~2,000 sq. ft. can support a 15–20 kW system\n"
          "That’s enough to power common lights, lifts, water pumps, or even be shared among flats (via group net metering)\n"
          "In Uttar Pradesh cities like Lucknow, Kanpur, and Agra, where standalone homes often have flat terraces, 5–10 kW systems are very feasible.",
        ),
        sectionTitle("Pro Tip: Don’t Guess — Get a Free Site Survey"),
        paragraph(
          "Even a rough estimate is good, but an actual rooftop assessment by professionals is the best way to:\n"
          "- Calculate available space\n"
          "- Assess shadow impact\n"
          "- Plan layout and orientation\n"
          "- Maximize output with minimal space\n\n"
          "We offer free site visits across Delhi, Noida, Ghaziabad, Lucknow, Kanpur, and other parts of UP.",
        ),
        sectionTitle("Final Takeaway"),
        paragraph(
          "You don’t need acres of land for solar—just a well-lit terrace can do the job. In most urban or semi-urban settings, even 300–500 sq. ft. can be enough for a powerful solar setup.\n\n"
          "Curious if your rooftop qualifies? Reach out to us for a no-obligation consultation. We’ll help you calculate how much power your roof can generate—and how much you can save!",
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleMap = {
      1: "How Rooftop Solar Works: A Simple Guide for Homeowners",
      2: "On-Grid vs Off-Grid: What’s Right for You in Delhi/UP?",
      3: "What Is Net Metering and How Can It Save You Money in 2025?",
      4: "Solar for Apartments and Societies: Is It Possible?",
      5: "How Much Roof Space Do You Need for a Solar System?",
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(titleMap[blogId] ?? "Blog Detail"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: blogContentById(blogId),
      ),
    );
  }
}
