class BookCategoryModel {
  late final int? id;
  late final String? code;
  late final String? name;
  late final int? bookCount;
  late final String? categoryCourseID;
  BookCategoryModel(
      {this.id, this.code, this.name, this.bookCount, this.categoryCourseID});

  BookCategoryModel.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int?,
        name = json['name'] as String?,
        code = json['code'] as String?,
        bookCount = json['bookcount'] as int?,
        categoryCourseID = json['categorycourseid'] as String?;

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'bookcount': bookCount,
        'categorycourseid': categoryCourseID
      };
}
