class LoginRequest {
  final String id;
  final String username;
  final String password;
  final String? otp;

  LoginRequest({
    this.id = "",
    required this.username,
    required this.password,
    this.otp,
  });

  Map<String, dynamic> toJson() {
    return {"id": id, "user_name": username, "password": password, "otp": otp};
  }
}
