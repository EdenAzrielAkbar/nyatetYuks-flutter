import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final Dio _dio = ApiClient().dio;

  // GET: Mengambil seluruh transaksi pengguna yang sedang login.
  Future<List<TransactionModel>> getTransactions() async {
    try {
      final response = await _dio.get('/transactions');

      final List<dynamic> data = response.data;

      return data
          .map(
            (item) =>
                TransactionModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  // GET: Mengambil satu transaksi berdasarkan ID.
  Future<TransactionModel> getTransaction(String id) async {
    try {
      final response = await _dio.get('/transactions/$id');

      return TransactionModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  // POST: Menambahkan transaksi baru.
  Future<TransactionModel> createTransaction({
    required String categoryId,
    required String title,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      final response = await _dio.post(
        '/transactions',
        data: {
          'categoryId': categoryId,
          'title': title,
          'amount': amount.toString(),
          'date': date.toIso8601String(),
          'note': note,
        },
      );

      return TransactionModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  // PATCH: Mengubah transaksi.
  Future<TransactionModel> updateTransaction({
    required String id,
    String? categoryId,
    String? title,
    double? amount,
    DateTime? date,
    String? note,
  }) async {
    try {
      final response = await _dio.patch(
        '/transactions/$id',
        data: {
          if (categoryId != null) 'categoryId': categoryId,
          if (title != null) 'title': title,
          if (amount != null) 'amount': amount.toString(),
          if (date != null) 'date': date.toIso8601String(),
          if (note != null) 'note': note,
        },
      );

      return TransactionModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  // DELETE: Menghapus transaksi.
  Future<void> deleteTransaction(String id) async {
    try {
      await _dio.delete('/transactions/$id');
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  // Mengambil pesan error dari backend.
  String _getErrorMessage(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final message = responseData['message'];

      if (message is List) {
        return message.join(', ');
      }

      if (message is String) {
        return message;
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke server';
    }

    return 'Terjadi kesalahan saat mengakses transaksi';
  }
}
