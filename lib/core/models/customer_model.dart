class CustomerModel {
  final String id;
  final String customId;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final DateTime? createdAt;

  CustomerModel({
    required this.id,
    required this.customId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.createdAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id']?.toString() ?? '',
      customId: json['custom_id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}
