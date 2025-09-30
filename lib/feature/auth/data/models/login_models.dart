class LoginRequest {
  final String email;
  final String password;
  final String? firebaseToken;

  LoginRequest({
    required this.email, 
    required this.password,
    this.firebaseToken,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'email': email,
      'password': password,
    };
    // Note: Do NOT include firebaseToken in body. It will be sent via Authorization header.
    return data;
  }
}

class LoginResponse {
  bool success;
  String message;
  Data? data;
  DateTime? timestamp;

  LoginResponse({
    required this.success,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    success: json["success"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
    timestamp: DateTime.parse(json["timestamp"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data?.toJson(),
    "timestamp": timestamp?.toIso8601String(),
  };
}

class Data {
  bool requiresTwoFactor;
  User user;
  String message;

  Data({
    required this.requiresTwoFactor,
    required this.user,
    required this.message,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    requiresTwoFactor: json["requiresTwoFactor"],
    user: User.fromJson(json["user"]),
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "requiresTwoFactor": requiresTwoFactor,
    "user": user.toJson(),
    "message": message,
  };
}

class User {
  String uid;
  String email;
  bool emailVerified;

  User({required this.uid, required this.email, required this.emailVerified});

  factory User.fromJson(Map<String, dynamic> json) => User(
    uid: json["uid"],
    email: json["email"],
    emailVerified: json["emailVerified"],
  );

  Map<String, dynamic> toJson() => {
    "uid": uid,
    "email": email,
    "emailVerified": emailVerified,
  };
}
