class Transaction {
  final String id;
  final double amount;
  final String description;
  final DateTime date;
  final bool isIncome;
  final String category;

  Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.date,
    required this.isIncome,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(), // Sqflite prefiere texto para las fechas
      'isIncome': isIncome
          ? 1
          : 0, // Sqflite no tiene booleanos nativos, usamos 0 y 1
      'category': category,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      amount: map['amount'],
      description: map['description'],
      date: DateTime.parse(map['date']),
      isIncome: map['isIncome'] == 1,
      category: map['category'],
    );
  }
}
