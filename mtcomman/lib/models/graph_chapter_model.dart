class GraphChapterModel {
  String? dataSetType;
  double? valTotal;
  double? valPerformed;

  GraphChapterModel({this.dataSetType, this.valTotal, this.valPerformed});

  GraphChapterModel.fromJson(Map<String, dynamic> json) {
    dataSetType = json['DataSetType'];
    valTotal = (json['YValTotal'] as num?)?.toDouble();
    valPerformed = (json['YValPerformed'] as num?)?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['DataSetType'] = dataSetType;
    data['YValTotal'] = valTotal;
    data['YValPerformed'] = valPerformed;

    return data;
  }
}
