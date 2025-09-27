class Vehicle {
  final int? id;
  final String make;
  final String model;
  final int year;
  final int mileage;
  final String? vin;

  Vehicle({
    this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.mileage,
    this.vin,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'],
      make: json['make'],
      model: json['model'],
      year: json['year'],
      mileage: json['mileage'],
      vin: json['vin'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'make': make,
      'model': model,
      'year': year,
      'mileage': mileage,
      'vin': vin,
    };
  }
}