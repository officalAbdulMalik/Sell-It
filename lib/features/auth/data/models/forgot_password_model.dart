class ForgotPasswordResponseModel {
  final bool? status;
  final String? msg;
  final int? otp;

  ForgotPasswordResponseModel({this.status, this.msg, this.otp});

  ForgotPasswordResponseModel copyWith({
    bool? status,
    String? msg,
    int? otp,
  }) =>
      ForgotPasswordResponseModel(
        status: status ?? this.status,
        msg: msg ?? this.msg,
        otp: otp ?? this.otp,
      );

  factory ForgotPasswordResponseModel.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordResponseModel(
        status: json["status"],
        msg: json["msg"],
        otp: json["otp"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "msg": msg,
        "otp": otp,
      };
}
