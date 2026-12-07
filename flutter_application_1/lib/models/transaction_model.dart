class TransactionModel {
  final String id;
  final String categoryId;
  final String categoryName;
  final String categoryType;
  final String title;
  final double amount;
  final DateTime date;
  final String? note;

  TransactionModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categoryType,
    required this.title,
    required this.amount,
    required this.date,
    this.note,
  });

  // Data untuk dikirim ke NestJS saat membuat atau mengubah transaksi.
  Map<String, dynamic> toJson() => {
    'categoryId': categoryId,
    'title': title,
    'amount': amount.toString(),
    'date': date.toIso8601String(),
    'note': note,
  };

  // Mengubah respons JSON dari NestJS menjadi TransactionModel.
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>?;

    return TransactionModel(
      id: json['id'].toString(),
      categoryId: (json['categoryId'] ?? category?['id']).toString(),
      categoryName: category?['name']?.toString() ?? '',
      categoryType: category?['type']?.toString() ?? '',
      title: json['title'].toString(),
      amount: double.parse(json['amount'].toString()),
      date: DateTime.parse(json['date'].toString()),
      note: json['note']?.toString(),
    );
  }
}
