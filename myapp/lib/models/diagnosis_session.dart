class DiagnosisSession {
  final int? id;
  final int vehicleId;
  final String symptomsDescription;
  final String recentIssues;
  final String priority;
  final DateTime? createdAt;

  DiagnosisSession({
    this.id,
    required this.vehicleId,
    required this.symptomsDescription,
    this.recentIssues = '',
    this.priority = 'medium',
    this.createdAt,
  });

  factory DiagnosisSession.fromJson(Map<String, dynamic> json) {
    return DiagnosisSession(
      id: json['id'],
      vehicleId: json['vehicle'],
      symptomsDescription: json['symptoms_description'],
      recentIssues: json['recent_issues'] ?? '',
      priority: json['priority'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicle': vehicleId,
      'symptoms_description': symptomsDescription,
      'recent_issues': recentIssues,
      'priority': priority,
    };
  }
}

class DiagnosisResult {
  final List<String> identifiedParts;
  final List<String> detectedIssues;
  final List<String> suggestedActions;
  final double? estimatedCostMin;
  final double? estimatedCostMax;
  final int? estimatedTimeHours;
  final double confidenceScore;

  DiagnosisResult({
    required this.identifiedParts,
    required this.detectedIssues,
    required this.suggestedActions,
    this.estimatedCostMin,
    this.estimatedCostMax,
    this.estimatedTimeHours,
    this.confidenceScore = 0.0,
  });

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    return DiagnosisResult(
      identifiedParts: List<String>.from(json['identified_parts'] ?? []),
      detectedIssues: List<String>.from(json['detected_issues'] ?? []),
      suggestedActions: List<String>.from(json['suggested_actions'] ?? []),
      estimatedCostMin: _parseDouble(json['estimated_cost_min']),
      estimatedCostMax: _parseDouble(json['estimated_cost_max']),
      estimatedTimeHours: json['estimated_time_hours'],
      confidenceScore: _parseDouble(json['confidence_score']) ?? 0.0,
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}