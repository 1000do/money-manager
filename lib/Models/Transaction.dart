class Transaction {
  final int? transactionId;
  final int accountId;
  final int categoryId;
  final String transactionType; // 'income' or 'expense'
  final double amount;
  final String? note;
  final String? transactionDate;

  // Các trường bổ sung từ JOIN categories để hiển thị ở UI
  final String? categoryName;
  final int? categoryIcon;

  Transaction({
    this.transactionId,
    required this.accountId,
    required this.categoryId,
    required this.transactionType,
    required this.amount,
    this.note,
    this.transactionDate,
    this.categoryName,
    this.categoryIcon,
  });

  Map<String, dynamic> toMap() {
    return {
      'transaction_id': transactionId,
      'account_id': accountId,
      'category_id': categoryId,
      'transaction_type': transactionType,
      'amount': amount,
      'note': note,
      'transaction_date': transactionDate,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      transactionId: map['transaction_id'] as int?,
      accountId: map['account_id'] as int,
      categoryId: map['category_id'] as int,
      transactionType: map['transaction_type'] as String,
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String?,
      transactionDate: map['transaction_date'] as String?,
      categoryName: map['category_name'] as String?,
      categoryIcon: map['category_icon'] as int?,
    );
  }
}
