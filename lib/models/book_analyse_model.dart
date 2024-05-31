class BookAnalyseModel {
  late final String? bookId;
  late final String? bookPageId;
  late final String? bookUserId;
  late final String? bookTocId;
  late final int? bookTimeSpent;

  BookAnalyseModel(
      {this.bookId,
      this.bookPageId,
      this.bookUserId,
      this.bookTocId,
      this.bookTimeSpent});

  BookAnalyseModel.fromJson(Map<String, dynamic> json)
      : bookId = json['book_id'] as String?,
        bookUserId = int.tryParse(json['book_user_id']).toString(),
        bookTocId = json['book_toc_id'] as String?,
        bookTimeSpent = json['book_time_spent'] as int?;

  Map<String, dynamic> toJson() => {
        'book_id': bookId,
        'book_page_id': bookPageId,
        'book_userid': bookUserId,
        'book_tocid': bookTocId,
        'book_time_spent': bookTimeSpent
      };
}
