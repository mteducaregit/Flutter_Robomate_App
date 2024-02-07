class BookAnalyseModel {
  late final int? id;
  late final String? bookId;
  late final String? bookPageId;
  late final String? bookUserId;
  late final String? bookTocId;
  late final String? bookTimeSpent;

  BookAnalyseModel(
      {this.id, this.bookId, this.bookPageId, this.bookUserId, this.bookTocId});

  BookAnalyseModel.fromJson(Map<String, dynamic> json)
      : bookId = json['book_id'] as String?,
        bookUserId = json['book_user_id'] as String?,
        bookTocId = json['book_toc_id'] as String?,
        bookTimeSpent = json['book_time_spent'] as String?;

  Map<String, dynamic> toJson() => {
        'id': id,
        'book_id': bookId,
        'book_user_id': bookUserId,
        'book_toc_id': bookTocId,
        'book_time_spent': bookTimeSpent
      };
}
