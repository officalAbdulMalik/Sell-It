class VerifyEmailResponseModel {
  final bool? success;
  final String? message;
  final String? token;
  final Map<String, dynamic>? user;

  VerifyEmailResponseModel({this.success, this.message, this.token, this.user});

  VerifyEmailResponseModel copyWith({
    bool? success,
    String? message,
    String? token,
    Map<String, dynamic>? user,
  }) =>
      VerifyEmailResponseModel(
        success: success ?? this.success,
        message: message ?? this.message,
        token: token ?? this.token,
        user: user ?? this.user,
      );

  factory VerifyEmailResponseModel.fromJson(Map<String, dynamic> json) =>
      VerifyEmailResponseModel(
        success: json["success"],
        message: json["message"],
        token: json["token"],
        user: json["user"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "token": token,
        "user": user,
      };
}
