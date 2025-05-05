class StateModel {
  List<StateItem> stateList;
  List<DistrictItem> districtList;
  List<PinCodeItem> pinCodeList;

  StateModel({
    required this.stateList,
    required this.districtList,
    required this.pinCodeList,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      stateList: List<StateItem>.from(
          json['StateList'].map((x) => StateItem.fromJson(x))),
      districtList: List<DistrictItem>.from(
          json['DistrictList'].map((x) => DistrictItem.fromJson(x))),
      pinCodeList: List<PinCodeItem>.from(
          json['PinCodeList'].map((x) => PinCodeItem.fromJson(x))),
    );
  }
}

class StateItem {
  String statename;
  StateItem({required this.statename});
  factory StateItem.fromJson(Map<String, dynamic> json) =>
      StateItem(statename: json['statename']);
}

class DistrictItem {
  String districtname;
  String statename;
  DistrictItem({required this.districtname, required this.statename});
  factory DistrictItem.fromJson(Map<String, dynamic> json) => DistrictItem(
        districtname: json['Districtname'],
        statename: json['statename'],
      );
}

class PinCodeItem {
  String pincode;
  String districtname;
  String statename;
  PinCodeItem(
      {required this.pincode,
      required this.districtname,
      required this.statename});
  factory PinCodeItem.fromJson(Map<String, dynamic> json) => PinCodeItem(
        pincode: json['Pincode'],
        districtname: json['Districtname'],
        statename: json['statename'],
      );
}
