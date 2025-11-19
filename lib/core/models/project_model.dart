//lib/core/models/project_model.dart
class ProjectModel {
  final int id;
  final String customId;
  final String name;
  final String description;
  final int customerId;
  final String? customerCustomId;
  final int assignedTo;
  final String? assignedUserCustomId;
  final double totalValue;
  final double advancePayment;
  final double mainPayment;
  final double finalPayment;
  final String? utilityProvider;
  int progress;
  final String status; // Added status field
  final DateTime? estimatedCompletion;
  final List<ProjectStageModel> stages;
  final List<ProjectUpdateModel> updates;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectModel({
    required this.id,
    required this.customId,
    required this.name,
    required this.description,
    required this.customerId,
    this.customerCustomId,
    required this.assignedTo,
    this.assignedUserCustomId,
    required this.totalValue,
    required this.advancePayment,
    required this.mainPayment,
    required this.finalPayment,
    this.utilityProvider,
    required this.progress,
    required this.status, // Added status parameter
    this.estimatedCompletion,
    required this.stages,
    required this.updates,
    required this.createdAt,
    required this.updatedAt,
  });

  // Add calculated progress getter
  int get calculatedProgress {
    if (stages.isEmpty) return 0;
    final completedStages = stages.where((stage) => stage.isCompleted).length;
    return ((completedStages / stages.length) * 100).round();
  }

  ProjectStageModel? get currentStage {
    if (stages.isEmpty) return null;
    for (final s in stages) {
      if (!s.isCompleted) return s;
    }
    return stages.last;
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    List<ProjectStageModel> stagesList = [];
    if (json['stages'] != null && json['stages'] is List) {
      stagesList = (json['stages'] as List)
          .map((e) => ProjectStageModel.fromJson(e))
          .toList();
    }

    List<ProjectUpdateModel> updatesList = [];
    if (json['updates'] != null && json['updates'] is List) {
      updatesList = (json['updates'] as List)
          .map((e) => ProjectUpdateModel.fromJson(e))
          .toList();
    }

    // Handle customer data structure - multiple possible formats
    String? customerCustomId;
    if (json['customer'] is Map<String, dynamic>) {
      customerCustomId = json['customer']['custom_id']?.toString();
    } else if (json['customer_custom_id'] != null) {
      customerCustomId = json['customer_custom_id']?.toString();
    }

    // Handle assigned user data structure - multiple possible formats
    String? assignedUserCustomId;
    if (json['assigned_user'] is Map<String, dynamic>) {
      assignedUserCustomId = json['assigned_user']['custom_id']?.toString();
    } else if (json['assigned_user_custom_id'] != null) {
      assignedUserCustomId = json['assigned_user_custom_id']?.toString();
    } else if (json['employee_custom_id'] != null) {
      assignedUserCustomId = json['employee_custom_id']?.toString();
    }

    // Handle customer ID - multiple possible formats
    int customerId = 0;
    if (json['customer_id'] != null) {
      customerId = json['customer_id'] is int
          ? json['customer_id']
          : int.tryParse(json['customer_id'].toString()) ?? 0;
    } else if (json['customer'] is Map<String, dynamic> &&
        json['customer']['id'] != null) {
      customerId = json['customer']['id'] is int
          ? json['customer']['id']
          : int.tryParse(json['customer']['id'].toString()) ?? 0;
    }

    // Handle assigned user ID - multiple possible formats
    int assignedTo = 0;
    if (json['assigned_to'] != null) {
      assignedTo = json['assigned_to'] is int
          ? json['assigned_to']
          : int.tryParse(json['assigned_to'].toString()) ?? 0;
    } else if (json['assigned_user'] is Map<String, dynamic> &&
        json['assigned_user']['id'] != null) {
      assignedTo = json['assigned_user']['id'] is int
          ? json['assigned_user']['id']
          : int.tryParse(json['assigned_user']['id'].toString()) ?? 0;
    } else if (json['employee_id'] != null) {
      assignedTo = json['employee_id'] is int
          ? json['employee_id']
          : int.tryParse(json['employee_id'].toString()) ?? 0;
    }

    final project = ProjectModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      customId:
          json['custom_id']?.toString() ??
          json['project_custom_id']?.toString() ??
          '',
      name: json['name']?.toString() ?? json['project_name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      customerId: customerId,
      customerCustomId: customerCustomId,
      assignedTo: assignedTo,
      assignedUserCustomId: assignedUserCustomId,
      totalValue: _toDouble(json['total_value']),
      advancePayment: _toDouble(json['advance_payment']),
      mainPayment: _toDouble(json['main_payment']),
      finalPayment: _toDouble(json['final_payment']),
      utilityProvider: json['utility_provider']?.toString(),
      progress: json['progress'] is int
          ? json['progress']
          : int.tryParse(json['progress'].toString()) ?? 0,
      status: json['status']?.toString() ?? 'pending', // Handle status field
      estimatedCompletion: json['estimated_completion'] != null
          ? DateTime.tryParse(json['estimated_completion'].toString())
          : null,
      stages: stagesList,
      updates: updatesList,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : DateTime.now(),
    );

    // Use calculated progress if backend doesn't provide it or if it's 0
    if ((project.progress == 0 || project.progress == null) &&
        stagesList.isNotEmpty) {
      project.progress = project.calculatedProgress;
    }

    return project;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'custom_id': customId,
      'name': name,
      'description': description,
      'customer_id': customerId,
      'customer_custom_id': customerCustomId,
      'assigned_to': assignedTo,
      'assigned_user_custom_id': assignedUserCustomId,
      'total_value': totalValue,
      'advance_payment': advancePayment,
      'main_payment': mainPayment,
      'final_payment': finalPayment,
      'utility_provider': utilityProvider,
      'progress': progress,
      'status': status,
      'estimated_completion': estimatedCompletion?.toIso8601String(),
      'stages': stages.map((stage) => stage.toJson()).toList(),
      'updates': updates.map((update) => update.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ProjectStageModel {
  final int id;
  final int projectId;
  final int order;
  final String name;
  final bool isCompleted;
  final String? notes;
  final double? amount;
  final String? receivedBy;
  final String? surveyEmployee;
  final DateTime? deliveryDate;
  final String? deliveryEmployee;
  final DateTime? installationStartDate;
  final DateTime? installationEndDate;
  final DateTime? inspectionDate;
  final String? inspectionBy;
  final DateTime? completedAt;
  final int? completedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectStageModel({
    required this.id,
    required this.projectId,
    required this.order,
    required this.name,
    required this.isCompleted,
    this.notes,
    this.amount,
    this.receivedBy,
    this.surveyEmployee,
    this.deliveryDate,
    this.deliveryEmployee,
    this.installationStartDate,
    this.installationEndDate,
    this.inspectionDate,
    this.inspectionBy,
    this.completedAt,
    this.completedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProjectStageModel.fromJson(Map<String, dynamic> json) {
    double? _toNullableDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val);
      return null;
    }

    DateTime? _toNullableDate(dynamic val) {
      if (val == null) return null;
      if (val is DateTime) return val;
      if (val is String) return DateTime.tryParse(val);
      return null;
    }

    return ProjectStageModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id'].toString()) ?? 0,
      order: json['order'] is int
          ? json['order']
          : int.tryParse(json['order'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      isCompleted: json['is_completed'] ?? false,
      notes: json['notes']?.toString(),
      amount: _toNullableDouble(json['amount']),
      receivedBy: json['received_by']?.toString(),
      surveyEmployee: json['survey_employee']?.toString(),
      deliveryDate: _toNullableDate(json['delivery_date']),
      deliveryEmployee: json['delivery_employee']?.toString(),
      installationStartDate: _toNullableDate(json['installation_start_date']),
      installationEndDate: _toNullableDate(json['installation_end_date']),
      inspectionDate: _toNullableDate(json['inspection_date']),
      inspectionBy: json['inspection_by']?.toString(),
      completedAt: _toNullableDate(json['completed_at']),
      completedBy: json['completed_by'] is int
          ? json['completed_by']
          : int.tryParse(json['completed_by'].toString()),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'order': order,
      'name': name,
      'is_completed': isCompleted,
      'notes': notes,
      'amount': amount,
      'received_by': receivedBy,
      'survey_employee': surveyEmployee,
      'delivery_date': deliveryDate?.toIso8601String(),
      'delivery_employee': deliveryEmployee,
      'installation_start_date': installationStartDate?.toIso8601String(),
      'installation_end_date': installationEndDate?.toIso8601String(),
      'inspection_date': inspectionDate?.toIso8601String(),
      'inspection_by': inspectionBy,
      'completed_at': completedAt?.toIso8601String(),
      'completed_by': completedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ProjectUpdateModel {
  final int id;
  final int projectId;
  final int userId;
  final String updateText;
  final String updateType;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectUpdateModel({
    required this.id,
    required this.projectId,
    required this.userId,
    required this.updateText,
    required this.updateType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProjectUpdateModel.fromJson(Map<String, dynamic> json) {
    return ProjectUpdateModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id'].toString()) ?? 0,
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id'].toString()) ?? 0,
      updateText: json['update_text']?.toString() ?? '',
      updateType: json['update_type']?.toString() ?? 'progress',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'user_id': userId,
      'update_text': updateText,
      'update_type': updateType,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
