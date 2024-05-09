class DemoYoutubeVideoModel {
  final DemoVideoData data;
  final bool b;
  final String msg;

  DemoYoutubeVideoModel({
    required this.data,
    required this.b,
    required this.msg,
  });

  factory DemoYoutubeVideoModel.fromJson(Map<String, dynamic> json) {
    return DemoYoutubeVideoModel(
      data: DemoVideoData.fromJson(json['data'] as Map<String, dynamic>),
      b: json['b'] as bool,
      msg: json['msg'] as String,
    );
  }
}

class DemoVideoData {
  final List<Tbcnt> tbcnt;
  final List<Tblst> tblst;

  DemoVideoData({
    required this.tbcnt,
    required this.tblst,
  });

  factory DemoVideoData.fromJson(Map<String, dynamic> json) {
    return DemoVideoData(
      tbcnt: (json['tbcnt'] as List<dynamic>? ?? [])
          .map((x) => Tbcnt.fromJson(x as Map<String, dynamic>))
          .toList(),
      tblst: (json['tblst'] as List<dynamic>? ?? [])
          .map((x) => Tblst.fromJson(x as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Tbcnt {
  final String id;
  final String cccode;
  final String ccname;
  final String ccode;
  final String path;
  final String desc;
  final String iconfont;
  final String displayname;
  final String graphics;
  final String colorcode;
  final String Boardcode;
  final String cccodeID;

  Tbcnt({
    required this.id,
    required this.cccode,
    required this.ccname,
    required this.ccode,
    required this.path,
    required this.desc,
    required this.iconfont,
    required this.displayname,
    required this.graphics,
    required this.colorcode,
    required this.Boardcode,
    required this.cccodeID,
  });

  factory Tbcnt.fromJson(Map<String, dynamic> json) {
    return Tbcnt(
      id: json['id'] as String,
      cccode: json['cccode'] as String,
      ccname: json['ccname'] as String,
      ccode: json['ccode'] as String,
      path: json['path'] as String,
      desc: json['desc'] as String,
      iconfont: json['iconfont'] as String,
      displayname: json['displayname'] as String,
      graphics: json['graphics'] as String,
      colorcode: json['colorcode'] as String,
      Boardcode: json['Boardcode'] as String,
      cccodeID: json['cccodeID'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "cccode": cccode,
        "ccname": ccname,
        "ccode": ccode,
        "path": path,
        "desc": desc,
        "iconfont": iconfont,
        "displayname": displayname,
        "graphics": graphics,
        "colorcode": colorcode,
        "Boardcode": Boardcode,
        "cccodeID": cccodeID
      };
}

class Tblst {
  final String code;
  final String name;

  Tblst({
    required this.code,
    required this.name,
  });

  factory Tblst.fromJson(Map<String, dynamic> json) {
    return Tblst(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }
  Map<String, dynamic> toJson() => {"code": code, "name": name};
}
