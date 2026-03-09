class Category {
  final int? categoryId;
  final String categoryName;

  Category({
    this.categoryId,
    required this.categoryName,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String,
    );
  }
}
