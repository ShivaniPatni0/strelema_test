import 'package:dio/dio.dart';
import '../../core/constants.dart';

class ApiService {
  final Dio _dio;

  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConstants.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ));

  /// Sends one grievance to the (mock) server.
  /// The Idempotency-Key header is the grievance ID so the server can ignore duplicates.
  Future<void> postGrievance(Map<String, dynamic> data) async {
    try {
      await _dio.post(
        '/posts',
        data: data,
        options: Options(headers: {'Idempotency-Key': data['id']}),
      );
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Network error');
    }
  }
}
