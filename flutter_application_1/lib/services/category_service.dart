import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../models/category_model.dart';

class CategoryService {
  final Dio _dio = ApiClient().dio;

  // Mengambil semua kategori pengguna
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get('/categories');

      final List<dynamic> data = response.data;

      return data
          .map(
            (item) => CategoryModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(
        error.response?.data?['message'] ?? 'Gagal mengambil kategori',
      );
    }
  }

  // Menambahkan kategori
  Future<CategoryModel> createCategory({
    required String name,
    required String type,
  }) async {
    try {
      final response = await _dio.post(
        '/categories',
        data: {'name': name, 'type': type},
      );

      return CategoryModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (error) {
      throw Exception(
        error.response?.data?['message'] ?? 'Gagal menambahkan kategori',
      );
    }
  }

  // Mengubah kategori
  Future<CategoryModel> updateCategory({
    required String id,
    String? name,
    String? type,
  }) async {
    try {
      final response = await _dio.patch(
        '/categories/$id',
        data: {if (name != null) 'name': name, if (type != null) 'type': type},
      );

      return CategoryModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (error) {
      throw Exception(
        error.response?.data?['message'] ?? 'Gagal memperbarui kategori',
      );
    }
  }

  // Menghapus kategori
  Future<void> deleteCategory(String id) async {
    try {
      await _dio.delete('/categories/$id');
    } on DioException catch (error) {
      throw Exception(
        error.response?.data?['message'] ?? 'Gagal menghapus kategori',
      );
    }
  }
}
