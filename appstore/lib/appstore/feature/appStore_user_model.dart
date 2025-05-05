class AppStoreUserModel {
  String? userCode;
  String? name;
  String? pincode;
  String? address;
  String? location;
  String? country;
  String? phone;
  String? firstName;
  String? lastName;
  String? stateName;
  String? districtName;
  String? latLong;
  String? userName;

  AppStoreUserModel({
    this.userCode,
    this.name,
    this.pincode,
    this.address,
    this.location,
    this.country,
    this.phone,
    this.firstName,
    this.lastName,
    this.stateName,
    this.districtName,
    this.latLong,
    this.userName,
  });

  /// Factory method for JSON deserialization
  factory AppStoreUserModel.fromJson(Map<String, dynamic> json) {
    return AppStoreUserModel(
      userCode: json["UserCode"],
      name: json["Name"],
      pincode: json["Pincode"],
      address: json["Address"],
      location: json["Location"],
      country: json["Country"],
      phone: json["Phone"],
      firstName: json["FirstName"],
      lastName: json["LastName"],
      stateName: json["StateName"],
      districtName: json["DistrictName"],
      latLong: json["LatLong"],
      userName: json["UserName"],
    );
  }

  /// Method for JSON serialization
  Map<String, dynamic> toJson() {
    return {
      "UserCode": userCode,
      "Name": name,
      "Pincode": pincode,
      "Address": address,
      "Location": location,
      "Country": country,
      "Phone": phone,
      "FirstName": firstName,
      "LastName": lastName,
      "StateName": stateName,
      "DistrictName": districtName,
      "LatLong": latLong,
      "UserName": userName,
    };
  }
}
