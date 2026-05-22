class VerifyEmailResponseModel {
  final bool? status;
  final String? msg;

  VerifyEmailResponseModel({this.status, this.msg});

  VerifyEmailResponseModel copyWith({
    bool? status,
    String? msg,
  }) =>
      VerifyEmailResponseModel(
        status: status ?? this.status,
        msg: msg ?? this.msg,
      );

  factory VerifyEmailResponseModel.fromJson(Map<String, dynamic> json) =>
      VerifyEmailResponseModel(
        status: json["status"],
        msg: json["msg"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "msg": msg,
      };
}
