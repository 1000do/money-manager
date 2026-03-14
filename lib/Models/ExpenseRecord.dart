class ExpenseRecord {
  final int? recordId;
  final int accountId;
  final double? warningAmount;
  final double? limitAmount;
  final String startDate;
  final String endDate;
  final bool warningToggle;
  final bool limitToggle;

  ExpenseRecord({
    this.recordId,
    required this.accountId,
    required this.warningAmount,
    required this.limitAmount,
    required this.startDate,
    required this.endDate,
    required this.warningToggle,
    required this.limitToggle
  });

  Map<String, dynamic> toJson() {
    return {
      'record_id': recordId,
      'account_id': accountId,
      'warning_amount': warningAmount,
      'limit_amount': limitAmount,
      'start_date': startDate,
      'end_date': endDate,
      'warning_toggle': warningToggle ? 1 : 0,
      'limit_toggle':limitToggle ? 1 : 0
    };
  }

  factory ExpenseRecord.fromJson(Map<String, dynamic> json) {
    return ExpenseRecord(
      recordId: json['record_id'] as int?,
      accountId: json['account_id'] as int,
      warningAmount: (json['warning_amount'] as num).toDouble(),
      limitAmount: (json['limit_amount'] as num).toDouble(),
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      warningToggle: json['warning_toggle'] as int == 1,
      limitToggle: json['limit_toggle'] as int == 1
    );
  }

}
