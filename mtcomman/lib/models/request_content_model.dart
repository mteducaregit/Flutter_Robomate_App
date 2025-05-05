class RequestContentModel {
  String? message;
  bool? hasToken;
  String? token;
  String? subTitlePath;

  RequestContentModel({
    this.message,
    this.hasToken,
    this.token,
    this.subTitlePath,
  });

  RequestContentModel.fromJson(Map<String, dynamic> map) {
    message = map['ContentUrl'];
    hasToken = map['hasToken'];
    token = map['Token'];
    subTitlePath = map['SubtitleUrl'];
  }

  Map<String, dynamic> toJson() {
    return {
      'ContentUrl': message,
      'hasToken': hasToken,
      'Token': token,
      'SubtitleUrl': subTitlePath,
    };
  }
}



