import 'dart:convert';

///This  model used for Request send  to LOCALDB

class BooksModel {
  final int? id;
  final String? bookWebid;
  final String? name;
  final String? displayname;
  final String? isbn;
  final int? authorCount;
  final String? metadata;
  final int? categoryId;
  final String? courseId;
  final String? totalpages;
  final String? dburl;
  final String? baseurl;
  final String? thumbnail;
  final int? diStatus;
  BooksModel(
      {this.id,
      this.bookWebid,
      this.name,
      this.displayname,
      this.isbn,
      this.authorCount,
      this.metadata,
      this.categoryId,
      this.courseId,
      this.totalpages,
      this.dburl,
      this.baseurl,
      this.thumbnail,
      this.diStatus = 0});

  BooksModel.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int?,
        bookWebid = json['bookwebid'] as String?,
        name = json['bookname'] as String?,
        displayname = json['displayname'] as String?,
        isbn = json['isbn'] as String?,
        authorCount = json['authorcount'] as int?,
        metadata = json['metadata'] as String?,
        totalpages = json['totalpages'] as String?,
        dburl = json['dburl'] as String?,
        baseurl = json['baseurl'] as String?,
        thumbnail = json['thumbnail'] as String?,
        categoryId = json['categoryid'] as int?,
        courseId = json['courseid'] as String?,
        diStatus = 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookwebid': bookWebid,
        'bookname': name,
        'displayname': displayname,
        'isbn': isbn,
        'authorcount': authorCount,
        'metadata': metadata,
        'categoryid': categoryId,
        'totalpages': totalpages,
        'dburl': dburl,
        'baseurl': baseurl,
        'thumbnail': thumbnail,
        'distatus': diStatus,
        'courseid': courseId
      };
}

class Author {
  final String? name;
  final String? description;

  Author({
    this.name,
    this.description,
  });

  Author.fromJson(Map<String, dynamic> json)
      : name = json['name'] as String?,
        description = json['description'] as String?;

  Map<String, dynamic> toJson() => {'name': name, 'description': description};
}
