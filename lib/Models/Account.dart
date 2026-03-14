class Account {
  final int? accountId;
  final String phone;
  final String password;
  final String? name;
  final double balance;
  final String? createdDate;
  final int status;

  Account({
    this.accountId,
    required this.phone,
    required this.password,
    this.name,
    required this.balance,
    this.createdDate,
    this.status = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'account_id': accountId,
      'phone': phone,
      'password': password,
      'name': name,
      'balance': balance,
      'created_date': createdDate,
      'status': status,
    };
  }

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      accountId: json['account_id'] as int?,
      phone: json['phone'] as String,
      password: json['password'] as String,
      name: json['name'] as String?,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      createdDate: json['created_date'] as String?,
      status: json['status'] as int? ?? 1,
    );
  }
}
