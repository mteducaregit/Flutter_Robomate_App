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
  late final String pdf;
  late final String tocId;
  late final String title;
  late final Startpage startPage;
  late final Endpage endPage;
  Tocitem({
    required this.pdf,
    required this.tocId,
    required this.title,
    required this.startPage,
    required this.endPage,
  });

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
    _data['startpage'] = startPage.toJson();
    _data['endpage'] = endPage.toJson();
    return _data;
  }
}

class Startpage {
  Startpage({
    required this.pageno,
    required this.display,
  });
  late final String pageno;
  late final String display;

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
  Endpage({
    required this.pageno,
    required this.display,
  });
  late final String pageno;
  late final String display;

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
