import 'dart:convert';

import 'package:mtcomman/models/product_model.dart';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  String? userCode;
  String? customerCode;
  String? centerCode;
  String? centerName;
  String? userName;
  String? firstName;
  String? middleName;
  String? lastName;
  String? emailId;
  String? contactNo1;
  String? contactNo2;
  String? address;
  String? location;
  String? pinCode;
  String? stateCode;
  String? stateName;
  String? countryCode;
  String? countryName;
  String? studentCode;
  String? sbEntryCode;
  DateTime? dateOfAdmission;
  double? totalFees;
  double? paymentMade;
  double? paymentPending;
  int? institutionId;
  String? profilePic;
   bool? isUAT ;
  List<ProductModel>? productDetails;
  UserModel({
    this.userCode,
    this.customerCode,
    this.centerCode,
    this.centerName,
    this.userName,
    this.firstName,
    this.middleName,
    this.lastName,
    this.emailId,
    this.contactNo1,
    this.contactNo2,
    this.address,
    this.location,
    this.pinCode,
    this.stateCode,
    this.stateName,
    this.countryCode,
    this.countryName,
    this.studentCode,
    this.sbEntryCode,
    this.dateOfAdmission,
    this.totalFees,
    this.paymentMade,
    this.paymentPending,
    this.institutionId,
    this.profilePic,
    this.isUAT
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        userCode: json["UserCode"],
        customerCode: json["CustomerCode"],
        centerCode: json["CenterCode"],
        centerName: json["CenterName"],
        userName: json["UserName"],
        firstName: json["FirstName"],
        middleName: json["MiddleName"],
        lastName: json["LastName"],
        emailId: json["EmailId"],
        contactNo1: json["ContactNo1"],
        contactNo2: json["ContactNo2"],
        address: json["Address"],
        location: json["Location"],
        pinCode: json["Pincode"],
        stateCode: json["StateCode"],
        stateName: json["StateName"],
        countryCode: json["CountryCode"],
        countryName: json["CountryName"],
        studentCode: json["StudentCode"],
        sbEntryCode: json["SBEntryCode"],
        dateOfAdmission: json["DateOfAdmission"] == null
            ? null
            : DateTime.parse(json["DateOfAdmission"]),
        totalFees: json["TotalFees"],
        paymentMade: json["PaymentMade"],
        paymentPending: json["PaymentPending"],
        institutionId: json["InstitutionId"],
        profilePic: json["ProfilePic"],
      isUAT:json["IsUAT"]==1?true:false
      );

  Map<String, dynamic> toJson() => {
        "UserCode": userCode,
        "CustomerCode": customerCode,
        "CenterCode": centerCode,
        "CenterName": centerName,
        "UserName": userName,
        "FirstName": firstName,
        "MiddleName": middleName,
        "LastName": lastName,
        "EmailId": emailId,
        "ContactNo1": contactNo1,
        "ContactNo2": contactNo2,
        "Address": address,
        "Location": location,
        "Pincode": pinCode,
        "StateCode": stateCode,
        "StateName": stateName,
        "CountryCode": countryCode,
        "CountryName": countryName,
        "StudentCode": studentCode,
        "SBEntryCode": sbEntryCode,
        "DateOfAdmission": dateOfAdmission?.toIso8601String(),
        "TotalFees": totalFees,
        "PaymentMade": paymentMade,
        "PaymentPending": paymentPending,
        "InstitutionId": institutionId,
        "ProfilePic": profilePic,
      };

  Map<String, dynamic> toDBJson() => {
    "UserCode": userCode,
    "CustomerCode": customerCode,
    "CenterCode": centerCode,
    "CenterName": centerName,
    "UserName": userName,
    "FirstName": firstName,
    "MiddleName": middleName,
    "LastName": lastName,
    "EmailId": emailId,
    "ContactNo1": contactNo1,
    "ContactNo2": contactNo2,
    "Address": address,
    "Location": location,
    "Pincode": pinCode,
    "StateCode": stateCode,
    "StateName": stateName,
    "CountryCode": countryCode,
    "CountryName": countryName,
    "StudentCode": studentCode,
    "SBEntryCode": sbEntryCode,
    "DateOfAdmission": dateOfAdmission?.toIso8601String(),
    "TotalFees": totalFees,
    "PaymentMade": paymentMade,
    "PaymentPending": paymentPending,
    "InstitutionId": institutionId,
    if( profilePic!=null)
    "ProfilePic": profilePic,
  };
}
