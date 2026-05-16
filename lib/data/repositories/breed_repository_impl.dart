import 'package:dio/dio.dart';
import '../../core/exceptions/app_exception.dart';
import '../models/breed_model.dart';

abstract class BreedRepository {
  Future<List<Breed>> getAllBreeds();
  Future<String> getRandomImageForBreed(String breed);
}

class BreedRepositoryImpl extends BreedRepository {
  final Dio _dio;
  BreedRepositoryImpl(this._dio);

  @override
  Future<List<Breed>> getAllBreeds() async {
    try {
      final response = await _dio.get('/breeds/list/all');
      final data = response.data as Map<String, dynamic>;
      final message = data['message'] as Map<String, dynamic>;
      return message.entries.map((e) {
        final subBreeds = (e.value as List<dynamic>).map((s) => s.toString()).toList();
        return Breed(name: e.key, subBreeds: subBreeds);
      }).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<String> getRandomImageForBreed(String breed) async {
    try {
      final response = await _dio.get('/breed/$breed/images/random');
      final data = response.data as Map<String, dynamic>;
      return data['message'] as String;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  AppException _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Connection timed out.');
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection.');
      case DioExceptionType.badResponse:
        return ServerException(message: 'Server error (${e.response?.statusCode}).');
      default:
        return const NetworkException(message: 'Something went wrong.');
    }
  }
}