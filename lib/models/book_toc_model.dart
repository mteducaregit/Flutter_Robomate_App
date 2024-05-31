class BookTocModel {
  late final List<Tocitem> tocitem;
  BookTocModel({required this.tocitem});

  BookTocModel.fromJson(Map<String, dynamic> json) {
    tocitem =
        List.from(json['tocitem']).map((e) => Tocitem.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['tocitem'] = tocitem.map((e) => e.toJson()).toList();
    return _data;
  }
}

class Tocitem {
  late final String? pdf;
  late final String? tocId;
  late final String? title;
  late final Startpage? startPage;
  late final Endpage? endPage;

  late final int? id;
  late final int? bookId;
  late final String? startPageNo;
  late final String? startPageDisplayName;
  late final String? endPageNo;
  late final String? endPageDisplayName;
  int? completeStatus;
  int? totalTimeSpent;

  Tocitem(
      {this.id,
      this.pdf,
      this.tocId,
      this.title,
      this.startPage,
      this.endPage,
      this.bookId,
      this.startPageNo,
      this.startPageDisplayName,
      this.endPageNo,
      this.endPageDisplayName,
      this.completeStatus,
      this.totalTimeSpent});

  Tocitem.fromJson(Map<String, dynamic> json) {
    pdf = json['pdf'];
    tocId = json['tocid'];
    title = json['Title'];
    startPage = Startpage.fromJson(json['startpage']);
    endPage = Endpage.fromJson(json['endpage']);
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['pdf'] = pdf;
    _data['tocid'] = tocId;
    _data['Title'] = title;
    _data['startpage'] = startPage?.toJson();
    _data['endpage'] = endPage?.toJson();
    return _data;
  }

  Tocitem.fromMap(Map<String, dynamic> json) {
    id = json['id'];
    bookId = json['book_id'];
    pdf = json['pdf'];
    tocId = json['toc_id'];
    title = json['title'];
    startPageNo = json['start_page_no'];
    startPageDisplayName = json['start_page_display'];
    endPageNo = json['end_page_no'];
    endPageDisplayName = json['start_page_no'];
    completeStatus = json['complete_status'];
  }

  Map<String, dynamic> toMap() {
    final _data = <String, dynamic>{};
    _data['book_id'] = bookId;
    _data['pdf'] = pdf;
    _data['toc_id'] = tocId;
    _data['title'] = title;
    _data['start_page_no'] = startPageNo;
    _data['start_page_display'] = startPageDisplayName;
    _data['end_page_no'] = endPageNo;
    _data['end_page_display'] = endPageDisplayName;
    _data['complete_status'] = completeStatus;
    return _data;
  }
}

class Startpage {
  String? pageno;
  String? display;
  Startpage({
    required this.pageno,
    required this.display,
  });

  Startpage.fromJson(Map<String, dynamic> json) {
    pageno = json['pageno'];
    display = json['display'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['pageno'] = pageno;
    _data['display'] = display;
    return _data;
  }
}

class Endpage {
  String? pageno;
  String? display;

  Endpage({
    required this.pageno,
    required this.display,
  });

  Endpage.fromJson(Map<String, dynamic> json) {
    pageno = json['pageno'];
    display = json['display'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['pageno'] = pageno;
    _data['display'] = display;
    return _data;
  }
}
