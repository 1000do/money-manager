class BudgetLimit {
  final int? budgetId;
  final int accountId;
  final double limitAmount;
  final String? startDate;
  final String? endDate;

  BudgetLimit({
    this.budgetId,
    required this.accountId,
    required this.limitAmount,
    this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'budget_id': budgetId,
      'account_id': accountId,
      'limit_amount': limitAmount,
      'start_date': startDate,
      'end_date': endDate,
    };
  }

  factory BudgetLimit.fromJson(Map<String, dynamic> json) {
    return BudgetLimit(
      budgetId: json['budget_id'] as int?,
      accountId: json['account_id'] as int,
      limitAmount: (json['limit_amount'] as num).toDouble(),
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
    );
  }
}
