/// Response returned by /api/auth/login, /api/auth/register, and /api/auth/otp/verify.
class AuthResponse {
  final String token;
  final int userId;
  final String username;
  final String role;

  const AuthResponse({
    required this.token,
    required this.userId,
    required this.username,
    required this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String? ?? '',
      userId: json['userId'] is int ? json['userId'] as int : int.parse(json['userId'].toString()),
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? 'CUSTOMER',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userId': userId,
      'username': username,
      'role': role,
    };
  }
}

/// Request payload for standard password login.
class LoginRequest {
  final String username;
  final String password;

  const LoginRequest({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'username': username.trim(),
        'password': password,
      };
}

/// Request payload for customer registration.
class RegisterRequest {
  final String username;
  final String email;
  final String password;
  final String role;
  final String displayName;
  final String address;
  final String phoneNumber;
  final String? vehicleNumber;

  const RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    this.role = 'CUSTOMER',
    required this.displayName,
    required this.address,
    required this.phoneNumber,
    this.vehicleNumber,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
      'role': role,
      'displayName': displayName.trim(),
      'address': address.trim(),
      'phoneNumber': phoneNumber.trim(),
    };
    if (vehicleNumber != null && vehicleNumber!.isNotEmpty) {
      map['vehicleNumber'] = vehicleNumber!.trim();
    }
    return map;
  }
}

/// Request payload to trigger phone OTP.
class OtpRequestRequest {
  final String phoneNumber;

  const OtpRequestRequest({required this.phoneNumber});

  Map<String, dynamic> toJson() => {
        'phoneNumber': phoneNumber.trim(),
      };
}

/// Response returned from /api/auth/otp/request.
class OtpRequestResponse {
  final String message;
  final String? otp;

  const OtpRequestResponse({
    required this.message,
    this.otp,
  });

  factory OtpRequestResponse.fromJson(Map<String, dynamic> json) {
    return OtpRequestResponse(
      message: json['message'] as String? ?? '',
      otp: json['otp'] as String?,
    );
  }
}

/// Request payload to verify phone OTP.
class OtpVerifyRequest {
  final String phoneNumber;
  final String code;

  const OtpVerifyRequest({
    required this.phoneNumber,
    required this.code,
  });

  Map<String, dynamic> toJson() => {
        'phoneNumber': phoneNumber.trim(),
        'code': code.trim(),
      };
}
