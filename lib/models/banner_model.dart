// To parse this JSON data, do
//
//     final bannerModelResponse = bannerModelResponseFromJson(jsonString);

import 'dart:convert';

BannerModelResponse bannerModelResponseFromJson(String str) => BannerModelResponse.fromJson(json.decode(str));

String bannerModelResponseToJson(BannerModelResponse data) => json.encode(data.toJson());

class BannerModelResponse {
  List<BannerModel>? banner;

  BannerModelResponse({
    this.banner,
  });

  factory BannerModelResponse.fromJson(Map<String, dynamic> json) => BannerModelResponse(
    banner: json["Banner"] == null ? [] : List<BannerModel>.from(json["Banner"]!.map((x) => BannerModel.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "Banner": banner == null ? [] : List<dynamic>.from(banner!.map((x) => x.toJson())),
  };
}

class BannerModel {
  dynamic sequence;
  String? bannerLink;
  String? linkType;
  String? thumbnailPath;
  String? subtitleUrl;

  BannerModel({
    this.sequence,
    this.bannerLink,
    this.linkType,
    this.thumbnailPath,
    this.subtitleUrl,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) => BannerModel(
    sequence: json["Sequence"],
    bannerLink: json["BannerLink"],
    linkType: json["LinkType"],
    thumbnailPath: json["ThumbnailPath"],
    subtitleUrl: json["SubtitleUrl"],
  );

  Map<String, dynamic> toJson() => {
    "Sequence": sequence,
    "BannerLink": bannerLink,
    "LinkType": linkType,
    "ThumbnailPath": thumbnailPath,
    "SubtitleUrl": subtitleUrl,
  };
}
