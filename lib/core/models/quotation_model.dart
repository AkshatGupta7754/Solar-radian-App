class Quotation {
  final String id;
  final String userId;
  final String customerName;
  final String customerMobile;
  final String state;
  final String quoteFor;
  final String systemType;
  final double capacity;
  final double rate;
  final String filePath;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? employeeName;

  // New fields from updated backend
  final String? maintenancePeriod;
  final String? tataKit;
  final String? batteryType;
  final int? batteryBackupHours;
  final String? stateSubsidy;
  final String? centralSubsidy;
  final double? centralSubsidyAmount;
  final double? stateSubsidyAmount;
  final double? totalSubsidy;
  final double? effectiveCost;
  final double? monthlyEnergyGeneration;
  final double? yearlyEnergyGeneration;
  final double? gbiAmount;
  final double? fiveYearsGbi;

  Quotation({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerMobile,
    required this.state,
    required this.quoteFor,
    required this.systemType,
    required this.capacity,
    required this.rate,
    required this.filePath,
    required this.totalAmount,
    required this.createdAt,
    required this.updatedAt,
    this.employeeName,
    this.maintenancePeriod,
    this.tataKit,
    this.batteryType,
    this.batteryBackupHours,
    this.stateSubsidy,
    this.centralSubsidy,
    this.centralSubsidyAmount,
    this.stateSubsidyAmount,
    this.totalSubsidy,
    this.effectiveCost,
    this.monthlyEnergyGeneration,
    this.yearlyEnergyGeneration,
    this.gbiAmount,
    this.fiveYearsGbi,
  });

  // Add image getter
  String get systemTypeImage {
    switch (systemType) {
      case 'On-Grid':
        return 'assets/images/solarimg.png';
      case 'Off-Grid':
        return 'assets/images/Offgridsolar.png';
      case 'Hybrid':
        return 'assets/images/hybrid.png';
      default:
        return 'assets/images/solarimg.png';
    }
  }

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      customerName: json['customer_name'],
      customerMobile: json['customer_mobile'],
      state: json['state'],
      quoteFor: json['quote_for'],
      systemType: json['system_type'],
      capacity: double.parse(json['capacity'].toString()),
      rate: double.parse(json['rate'].toString()),
      filePath: json['file_path'],
      totalAmount: double.parse(json['total_amount'].toString()),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      employeeName: json['user'] != null ? json['user']['name'] : null,

      // New fields
      maintenancePeriod: json['maintenance_period'],
      tataKit: json['tata_kit'],
      batteryType: json['battery_type'],
      batteryBackupHours: json['battery_backup_hours'] != null
          ? int.parse(json['battery_backup_hours'].toString())
          : null,
      stateSubsidy: json['state_subsidy'],
      centralSubsidy: json['central_subsidy'],
      centralSubsidyAmount: json['central_subsidy_amount'] != null
          ? double.parse(json['central_subsidy_amount'].toString())
          : null,
      stateSubsidyAmount: json['state_subsidy_amount'] != null
          ? double.parse(json['state_subsidy_amount'].toString())
          : null,
      totalSubsidy: json['total_subsidy'] != null
          ? double.parse(json['total_subsidy'].toString())
          : null,
      effectiveCost: json['effective_cost'] != null
          ? double.parse(json['effective_cost'].toString())
          : null,
      monthlyEnergyGeneration: json['monthly_energy_generation'] != null
          ? double.parse(json['monthly_energy_generation'].toString())
          : null,
      yearlyEnergyGeneration: json['yearly_energy_generation'] != null
          ? double.parse(json['yearly_energy_generation'].toString())
          : null,
      gbiAmount: json['gbi_amount'] != null
          ? double.parse(json['gbi_amount'].toString())
          : null,
      fiveYearsGbi: json['five_years_gbi'] != null
          ? double.parse(json['five_years_gbi'].toString())
          : null,
    );
  }
}
