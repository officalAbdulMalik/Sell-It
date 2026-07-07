class UserModel {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final bool? isVerified;
  final String? authProvider;

  UserModel({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.isVerified,
    this.authProvider,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] ?? json['_id'] ?? json['uid'],
    name: json['name'] ?? json['fullname'],
    email: json['email'],
    phone: json['phone'],
    isVerified: json['isVerified'] ?? json['emailVerified'],
    authProvider: json['authProvider'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'isVerified': isVerified,
    'authProvider': authProvider,
  };
}

class LoginResponseModel {
  final bool? success;
  final String? message;
  final String? token;
  final UserModel? user;

  // Legacy aliases so existing BLoC comparisons still work
  bool? get status => success;
  String? get msg => message;
  String? get id => user?.id;

  LoginResponseModel({this.success, this.message, this.token, this.user});

  LoginResponseModel copyWith({
    bool? success,
    String? message,
    String? token,
    UserModel? user,
  }) => LoginResponseModel(
    success: success ?? this.success,
    message: message ?? this.message,
    token: token ?? this.token,
    user: user ?? this.user,
  );

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        success: json['success'],
        message: json['message'],
        token: json['token'],
        user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'token': token,
    'user': user?.toJson(),
  };
}
