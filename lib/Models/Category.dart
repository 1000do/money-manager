class Category {
  final int? categoryId;
  final int accountId;
  final String categoryName;

  Category({
    this.categoryId,
    required this.accountId,
    required this.categoryName,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'account_id': accountId,
      'category_name': categoryName,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] as int?,
      accountId: json['account_id'] as int,
      categoryName: json['category_name'] as String,
    );
  }
}
