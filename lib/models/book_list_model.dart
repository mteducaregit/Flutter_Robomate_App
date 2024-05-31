import 'dart:convert';

///This  model used for Request send  to LOCALDB
BookListModel BookListModelModelResponseFromJson(String str) =>
    BookListModel.fromJson(json.decode(str));

String BookListModelModelResponseToJson(BookListModel data) =>
    json.encode(data.toJson());

class BookListModel {
  final Add? add;
  final String? ludt;

  BookListModel({
    this.add,
    this.ludt,
  });

  BookListModel.fromJson(Map<String, dynamic> json)
      : add = (json['Add'] as Map<String, dynamic>?) != null
            ? Add.fromJson(json['Add'] as Map<String, dynamic>)
            : null,
        ludt = json['ludt'] as String?;

  Map<String, dynamic> toJson() => {'Add': add?.toJson(), 'ludt': ludt};
}

class Add {
  final List<Subject>? subject;

  Add({
    this.subject,
  });

  Add.fromJson(Map<String, dynamic> json)
      : subject = (json['subject'] as List?)
            ?.map((dynamic e) => Subject.fromJson(e as Map<String, dynamic>))
            .toList();

  Map<String, dynamic> toJson() =>
      {'subject': subject?.map((e) => e.toJson()).toList()};
}

class Subject {
  final String? name;
  final String? code;
  final List<Books>? books;

  Subject({
    this.name,
    this.code,
    this.books,
  });

  Subject.fromJson(Map<String, dynamic> json)
      : name = json['name'] as String?,
        code = json['code'] as String?,
        books = (json['books'] as List?)
            ?.map((dynamic e) => Books.fromJson(e as Map<String, dynamic>))
            .toList();

  Map<String, dynamic> toJson() => {
        'name': name,
        'code': code,
        'books': books?.map((e) => e.toJson()).toList()
      };
}

class Books {
  final int? id;
  final String? bookid;
  final String? name;
  final String? displayname;
  final String? isbn;
  final String? version;
  final int? authorCount;
  final String? metadata;
  final String? totalpages;
  final bool? isonline;
  final String? dburl;
  final String? baseurl;
  final String? thumbnail;
  final int? categoryId;
  final String? courseId;
  final int? diStatus;
  int? bookCompleteStatus;
  int? totalTimeSpent;
  Books(
      {this.id,
      this.bookid,
      this.name,
      this.displayname,
      this.isbn,
      this.version,
      this.authorCount,
      this.metadata,
      this.totalpages,
      this.isonline,
      this.dburl,
      this.baseurl,
      this.thumbnail,
      this.categoryId,
      this.courseId,
      this.diStatus});

  Books.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int?,
        bookid = json['bookid'] as String?,
        name = json['name'] as String?,
        displayname = json['displayname'] as String?,
        isbn = json['isbn'] as String?,
        version = json['version'] as String?,
        authorCount = (json['author'] as List?)?.length,
        metadata = json['metadata'] as String?,
        totalpages = json['totalpages'] as String?,
        isonline = json['isonline'] as bool?,
        dburl = json['dburl'] as String?,
        baseurl = json['baseurl'] as String?,
        categoryId = json['categoryid'] as int?,
        courseId = json['courseid'] as String?,
        thumbnail = json['thumbnail'] as String?,
        diStatus = 0;

  Map<String, dynamic> toJson() => {
        'bookid': bookid,
        'bookname': name,
        'displayname': displayname,
        'isbn': isbn,
        'authorcount': authorCount,
        'metadata': metadata,
        'totalpages': totalpages,
        'dburl': dburl,
        'baseurl': baseurl,
        'thumnail': thumbnail,
        'distatus': diStatus
      };

  Books.fromMap(Map<String, dynamic> json)
      : id = json['id'] as int?,
        bookid = json['bookwebid'] as String?,
        name = json['bookname'] as String?,
        displayname = json['displayname'] as String?,
        isbn = json['isbn'] as String?,
        authorCount = json['authorcount'] as int?,
        metadata = json['metadata'] as String?,
        isonline = json['isonline'] as bool?,
        totalpages = json['totalpages'] as String?,
        dburl = json['dburl'] as String?,
        baseurl = json['baseurl'] as String?,
        thumbnail = json['thumbnail'] as String?,
        categoryId = json['categoryid'] as int?,
        courseId = json['courseid'] as String?,
        version = json['version'] as String?,
        diStatus = 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'bookwebid': bookid,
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
