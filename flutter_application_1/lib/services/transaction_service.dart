import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';

class TransactionService {
  static const String _transactionsKey = 'transactions';

  Future<List<TransactionModel>> _getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_transactionsKey) ?? [];
    return data
        .map((e) => TransactionModel.fromJson(jsonDecode(e)))
        .toList();
  }

  Future<void> _saveAll(List<TransactionModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _transactionsKey,
      list.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<List<TransactionModel>> getByUser(String userId) async {
    final all = await _getAll();
    final list = all.where((t) => t.userId == userId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> add(TransactionModel transaction) async {
    final all = await _getAll();
    all.add(transaction);
    await _saveAll(all);
  }

  Future<void> update(TransactionModel transaction) async {
    final all = await _getAll();
    final index = all.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      all[index] = transaction;
      await _saveAll(all);
    }
  }

  Future<void> delete(String id) async {
    final all = await _getAll();
    all.removeWhere((t) => t.id == id);
    await _saveAll(all);
  }
}