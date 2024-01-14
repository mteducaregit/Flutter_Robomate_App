import 'dart:convert';

RegisterUserModel registerUserModelFromJson(String str) =>
    RegisterUserModel.fromJson(json.decode(str));

String registerUserModelToJson(RegisterUserModel data) =>
    json.encode(data.toJson());

class RegisterUserModel {
  String? firstName;
  String? userName;
  String? emailId;
  String? contactNo1;
  String? password;
  String? promoCode;
  RegisterUserModel(
      {this.firstName,
      this.userName,
      this.emailId,
      this.contactNo1,
      this.password,
      this.promoCode});
  factory RegisterUserModel.fromJson(Map<String, dynamic> json) =>
      RegisterUserModel(
          userName: json["UserName"],
          firstName: json["FirstName"],
          emailId: json["EmailId"],
          contactNo1: json["ContactNo1"],
          password: json["Password"],
          promoCode: json["PromoCode"]);

  Map<String, dynamic> toJson() => {
        if (userName != null && userName!.isNotEmpty) "UserName": userName,
        if (firstName != null && firstName!.isNotEmpty) "FirstName": firstName,
        if (emailId != null && emailId!.isNotEmpty) "EmailId": emailId,
        if (contactNo1 != null && contactNo1!.isNotEmpty)
          "ContactNo1": contactNo1,
        if (password != null && password!.isNotEmpty) "Password": password,
        if (promoCode != null && promoCode!.isNotEmpty) "PromoCode": promoCode,
      };
}
