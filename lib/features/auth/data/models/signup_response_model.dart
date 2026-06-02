class SignupResponseModel {
  final bool? success;
  final String? otpCode;
  final String? message;

  SignupResponseModel({this.success, this.otpCode, this.message});

  factory SignupResponseModel.fromJson(Map<String, dynamic> json) =>
      SignupResponseModel(
        success: json["success"],
        otpCode: json["otpCode"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "otpCode": otpCode,
        "message": message,
      };
}
