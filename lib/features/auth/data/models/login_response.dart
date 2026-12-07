import 'auth_tokens.dart';
import 'user_model.dart';

final class LoginResponse {
  const LoginResponse({
    required this.tokens,
    required this.user,
  });

  final AuthTokens tokens;
  final UserModel user;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      tokens: AuthTokens.fromJson(json),
      user: UserModel.fromJson(
        json['user'] as Map<String, dynamic>,
      ),
    );
  }
}
