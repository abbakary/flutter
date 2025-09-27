import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/vehicle.dart';
import '../models/diagnosis_session.dart';
import '../services/api_service.dart';

class DiagnosisProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;
  DiagnosisSession? _currentSession;
  DiagnosisResult? _diagnosisResult;
  Map<String, dynamic>? _report;
  bool _isLoading = false;
  String? _error;

  List<Vehicle> get vehicles => _vehicles;
  Vehicle? get selectedVehicle => _selectedVehicle;
  DiagnosisSession? get currentSession => _currentSession;
  DiagnosisResult? get diagnosisResult => _diagnosisResult;
  Map<String, dynamic>? get report => _report;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadVehicles() async {
    setLoading(true);
    try {
      _vehicles = await _apiService.getVehicles();
      setError(null);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> createVehicle(Vehicle vehicle) async {
    setLoading(true);
    try {
      final newVehicle = await _apiService.createVehicle(vehicle);
      _vehicles.add(newVehicle);
      _selectedVehicle = newVehicle;
      setError(null);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  Future<void> createDiagnosisSession(String symptoms, String recentIssues, String priority) async {
    if (_selectedVehicle == null) {
      setError('Please select a vehicle first');
      return;
    }

    setLoading(true);
    try {
      final session = DiagnosisSession(
        vehicleId: _selectedVehicle!.id!,
        symptomsDescription: symptoms,
        recentIssues: recentIssues,
        priority: priority,
      );
      
      _currentSession = await _apiService.createDiagnosisSession(session);
      setError(null);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> uploadImage(XFile imageFile, String partName) async {
    if (_currentSession == null) {
      setError('No active diagnosis session');
      return;
    }

    setLoading(true);
    try {
      await _apiService.uploadImage(_currentSession!.id!, imageFile, partName);
      setError(null);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> runDiagnosis() async {
    if (_currentSession == null) {
      setError('No active diagnosis session');
      return;
    }

    setLoading(true);
    try {
      _diagnosisResult = await _apiService.runDiagnosis(_currentSession!.id!);
      setError(null);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> generateReport() async {
    if (_currentSession == null) {
      setError('No active diagnosis session');
      return;
    }

    setLoading(true);
    try {
      _report = await _apiService.generateReport(_currentSession!.id!);
      setError(null);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  void reset() {
    _currentSession = null;
    _diagnosisResult = null;
    _report = null;
    _error = null;
    notifyListeners();
  }
}