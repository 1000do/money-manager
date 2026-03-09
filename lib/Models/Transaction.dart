class Transaction {
  final int? transactionId;
  final int accountId;
  final int categoryId;
  final String transactionType; // 'income' or 'expense'
  final double amount;
  final String? note;
  final String? transactionDate;

  Transaction({
    this.transactionId,
    required this.accountId,
    required this.categoryId,
    required this.transactionType,
    required this.amount,
    this.note,
    this.transactionDate,
  });

  Map<String, dynamic> toJson() {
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

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      transactionId: json['transaction_id'] as int?,
      accountId: json['account_id'] as int,
      categoryId: json['category_id'] as int,
      transactionType: json['transaction_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      transactionDate: json['transaction_date'] as String?,
    );
  }
}
