class Inspection {
  final int? id;
  final int vehicleId;
  final String type;
  final DateTime scheduledDate;
  final String status;
  final String? notes;
  final List<String> checkedItems;
  final DateTime? completedDate;
  final double? cost;

  Inspection({
    this.id,
    required this.vehicleId,
    required this.type,
    required this.scheduledDate,
    this.status = 'scheduled',
    this.notes,
    this.checkedItems = const [],
    this.completedDate,
    this.cost,
  });

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'],
      vehicleId: json['vehicle_id'],
      type: json['type'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      status: json['status'],
      notes: json['notes'],
      checkedItems: List<String>.from(json['checked_items'] ?? []),
      completedDate: json['completed_date'] != null 
          ? DateTime.parse(json['completed_date']) 
          : null,
      cost: json['cost']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicle_id': vehicleId,
      'type': type,
      'scheduled_date': scheduledDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'checked_items': checkedItems,
      'completed_date': completedDate?.toIso8601String(),
      'cost': cost,
    };
  }
}

class InspectionTemplate {
  final String type;
  final List<String> checklistItems;
  final int estimatedDuration;

  InspectionTemplate({
    required this.type,
    required this.checklistItems,
    required this.estimatedDuration,
  });

  static List<InspectionTemplate> getTemplates() {
    return [
      InspectionTemplate(
        type: 'Basic Safety',
        checklistItems: [
          'Check tire pressure and tread depth',
          'Test brake functionality',
          'Inspect lights and signals',
          'Check fluid levels',
          'Test battery and charging system',
          'Inspect windshield wipers',
        ],
        estimatedDuration: 30,
      ),
      InspectionTemplate(
        type: 'Comprehensive',
        checklistItems: [
          'Engine performance check',
          'Transmission inspection',
          'Brake system analysis',
          'Suspension and steering',
          'Exhaust system check',
          'Air conditioning system',
          'Electrical system test',
          'Tire and wheel alignment',
          'Fluid levels and leaks',
          'Belt and hose inspection',
        ],
        estimatedDuration: 90,
      ),
      InspectionTemplate(
        type: 'Pre-Purchase',
        checklistItems: [
          'Complete engine diagnostics',
          'Body and paint inspection',
          'Interior condition check',
          'All mechanical systems',
          'Accident history verification',
          'Maintenance records review',
          'Test drive evaluation',
          'Market value assessment',
        ],
        estimatedDuration: 120,
      ),
    ];
  }
}