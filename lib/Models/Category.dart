class Category {
  final int? categoryId;
  final String categoryName;
  final int? categoryIcon; // icon as codePoint

  Category({
    this.categoryId,
    required this.categoryName,
    this.categoryIcon,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'category_icon': categoryIcon,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String,
      categoryIcon: json['category_icon'] as int?,
    );
  }
}
