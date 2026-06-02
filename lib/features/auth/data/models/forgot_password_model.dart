class ForgotPasswordResponseModel {
  final bool? success;
  final String? message;
  final String? otp;

  // Backward-compatible getters so BLoC checks still work
  bool? get status => success;
  String? get msg => message;

  ForgotPasswordResponseModel({this.success, this.message, this.otp});

  ForgotPasswordResponseModel copyWith({
    bool? success,
    String? message,
    String? otp,
  }) => ForgotPasswordResponseModel(
    success: success ?? this.success,
    message: message ?? this.message,
    otp: otp ?? this.otp,
  );

  factory ForgotPasswordResponseModel.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordResponseModel(
        success: json['success'],
        message: json['message'],
        otp: json['data']?['otp']?.toString(),
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': {'otp': otp},
  };
}
