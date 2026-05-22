class LoginResponseModel {
  final bool? status;
  final String? msg;
  final String? id;
  final String? token;

  LoginResponseModel({this.status, this.msg, this.id, this.token});

  LoginResponseModel copyWith({
    bool? status,
    String? msg,
    String? id,
    String? token,
  }) => LoginResponseModel(
    status: status ?? this.status,
    msg: msg ?? this.msg,
    id: id ?? this.id,
    token: token ?? this.token,
  );

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        status: json["status"],
        msg: json["msg"],
        id: json["id"],
        token: json["token"],
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "msg": msg,
    "id": id,
    "token": token,
  };
}
