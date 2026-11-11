import 'package:subsyra/data/models/auth/user_model.dart';

/// Login response payload supporting standard token grant or 2FA challenge step.
class LoginResponseModel {
  final String token;
  final int? sessionId;
  final UserModel user;
  final bool requires2fa;
  final String? challengeToken;

  LoginResponseModel({
    required this.token,
    this.sessionId,
    required this.user,
    this.requires2fa = false,
    this.challengeToken,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final requires2fa = json['requires_2fa'] as bool? ?? false;
    return LoginResponseModel(
      token: json['token'] as String? ?? '',
      sessionId: json['session_id'] as int?,
      requires2fa: requires2fa,
      challengeToken: json['challenge_token'] as String?,
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      if (sessionId != null) 'session_id': sessionId,
      'requires_2fa': requires2fa,
      if (challengeToken != null) 'challenge_token': challengeToken,
      'user': user.toJson(),
    };
  }
}
