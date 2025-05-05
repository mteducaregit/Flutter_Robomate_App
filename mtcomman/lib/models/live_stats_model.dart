class LiveStatsModel {
  List<StatData>? statData;

  LiveStatsModel({
    this.statData,
  });

  LiveStatsModel.fromJson(Map<String, dynamic> json) {
    statData = (json['StatData'] as List?)
        ?.map((dynamic e) => StatData.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};
    json['StatData'] = statData?.map((e) => e.toJson()).toList();
    return json;
  }
}

class StatData {
  String? header;
  List<Items>? items;

  StatData({
    this.header,
    this.items,
  });

  StatData.fromJson(Map<String, dynamic> json) {
    header = json['Header'] as String?;
    items = (json['items'] as List?)
        ?.map((dynamic e) => Items.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};
    json['Header'] = header;
    json['items'] = items?.map((e) => e.toJson()).toList();
    return json;
  }
}

class Items {
  String? parameter;
  int? count;

  Items({
    this.parameter,
    this.count,
  });

  Items.fromJson(Map<String, dynamic> json) {
    parameter = json['Parameter'] as String?;
    count = json['Count'] as int?;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};
    json['Parameter'] = parameter;
    json['Count'] = count;
    return json;
  }
}
