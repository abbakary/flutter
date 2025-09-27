import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../models/vehicle.dart';
import '../models/diagnosis_session.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
  }

  Future<List<Vehicle>> getVehicles() async {
    try {
      final response = await _dio.get('/vehicles/');
      return (response.data as List)
          .map((json) => Vehicle.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load vehicles: $e');
    }
  }

  Future<Vehicle> createVehicle(Vehicle vehicle) async {
    try {
      final response = await _dio.post('/vehicles/', data: vehicle.toJson());
      return Vehicle.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create vehicle: $e');
    }
  }

  Future<DiagnosisSession> createDiagnosisSession(DiagnosisSession session) async {
    try {
      final response = await _dio.post('/diagnosis-sessions/', data: session.toJson());
      return DiagnosisSession.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create diagnosis session: $e');
    }
  }

  Future<void> uploadImage(int sessionId, XFile imageFile, String partName) async {
    try {
      final bytes = await imageFile.readAsBytes();
      FormData formData = FormData.fromMap({
        'diagnosis_session': sessionId,
        'part_name': partName,
        'image': MultipartFile.fromBytes(
          bytes,
          filename: imageFile.name,
        ),
      });

      await _dio.post(
        '/diagnosis-sessions/$sessionId/upload_image/',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<DiagnosisResult> runDiagnosis(int sessionId) async {
    try {
      final response = await _dio.post('/diagnosis-sessions/$sessionId/run_diagnosis/');
      return DiagnosisResult.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to run diagnosis: $e');
    }
  }

  Future<Map<String, dynamic>> generateReport(int sessionId) async {
    try {
      final response = await _dio.get('/diagnosis-sessions/$sessionId/generate_report/');
      return response.data;
    } catch (e) {
      throw Exception('Failed to generate report: $e');
    }
  }
}