enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String category;
  final TransactionType type;
  final DateTime date;
  final String? notes;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    this.notes,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawType = json["type"]?.toString().toLowerCase() ?? "income";
    final createdAt = json["createdAt"]?.toString() ?? "";

    return TransactionModel(
      id: json["_id"]?.toString() ?? "",
      title: json["title"]?.toString() ?? "",
      amount: (json["amount"] is num)
          ? (json["amount"] as num).toDouble()
          : double.tryParse(json["amount"]?.toString() ?? "") ?? 0.0,
      category: json["category"]?.toString() ?? "",
      type: rawType == "expense"
          ? TransactionType.expense
          : TransactionType.income,
      date: DateTime.tryParse(createdAt) ?? DateTime.now(),
      notes: json["note"]?.toString(),
    );
  }
}
