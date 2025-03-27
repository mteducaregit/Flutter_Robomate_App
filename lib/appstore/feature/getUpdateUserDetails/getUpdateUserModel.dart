class GetUpdateUsermodel {
  final String rplCode;
  final String rplMsg;

  GetUpdateUsermodel({required this.rplCode, required this.rplMsg});

  factory GetUpdateUsermodel.fromJson(Map<String, dynamic> json) {
    return GetUpdateUsermodel(
      rplCode: json['RPLCode'] ?? '',
      rplMsg: json['RPLMsg'] ?? '',
    );
  }
}
