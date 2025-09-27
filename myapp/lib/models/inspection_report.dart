class InspectionReport {
  final String inspectionId;
  final String vehicleInfo;
  final String inspectionType;
  final DateTime completedDate;
  final String inspector;
  final int totalSteps;
  final int completedSteps;
  final double completionPercentage;
  final List<InspectionItem> items;
  final List<String> criticalIssues;
  final List<String> recommendations;
  final double estimatedRepairCost;
  final String overallCondition;
  final String nextInspectionDue;

  InspectionReport({
    required this.inspectionId,
    required this.vehicleInfo,
    required this.inspectionType,
    required this.completedDate,
    required this.inspector,
    required this.totalSteps,
    required this.completedSteps,
    required this.completionPercentage,
    required this.items,
    required this.criticalIssues,
    required this.recommendations,
    required this.estimatedRepairCost,
    required this.overallCondition,
    required this.nextInspectionDue,
  });
}

class InspectionItem {
  final String name;
  final String status; // 'pass', 'fail', 'warning', 'not_checked'
  final String notes;
  final List<String> photoUrls;
  final String recommendation;
  final double? estimatedCost;

  InspectionItem({
    required this.name,
    required this.status,
    required this.notes,
    required this.photoUrls,
    required this.recommendation,
    this.estimatedCost,
  });
}