import '../../../core/security/token_storage.dart';
import 'auth_remote_data_source.dart';
import 'models/auth_tokens.dart';
import 'models/login_response.dart';
import 'models/otp_request_response.dart';
import 'models/otp_verify_response.dart';
import 'models/password_reset_response.dart';
import 'models/register_response.dart';
import 'models/user_model.dart';

final class AuthRepository {
  const AuthRepository(
    this._remoteDataSource,
    this._tokenStorage,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final result = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    await _tokenStorage.saveTokens(
      accessToken: result.tokens.access,
      refreshToken: result.tokens.refresh,
    );

    return result;
  }

  Future<RegisterResponse> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) {
    return _remoteDataSource.register(
      email: email,
      username: username,
      password: password,
      displayName: displayName,
    );
  }

  Future<OtpRequestResponse> requestVerificationOtp({
    required String email,
  }) {
    return _remoteDataSource.requestVerificationOtp(email: email);
  }

  Future<OtpVerifyResponse> verifyOtp({
    required String email,
    required String code,
  }) {
    return _remoteDataSource.verifyOtp(
      email: email,
      code: code,
    );
  }

  Future<AuthTokens?> refreshSession() async {
    final refreshToken = await _tokenStorage.readRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    final newTokens = await _remoteDataSource.refreshTokens(
      refreshToken: refreshToken,
    );

    await _tokenStorage.saveTokens(
      accessToken: newTokens.access,
      refreshToken: newTokens.refresh,
    );

    return newTokens;
  }

  Future<void> logout() async {
    final accessToken = await _tokenStorage.readAccessToken();
    final refreshToken = await _tokenStorage.readRefreshToken();

    try {
      if (accessToken != null &&
          accessToken.isNotEmpty &&
          refreshToken != null &&
          refreshToken.isNotEmpty) {
        await _remoteDataSource.logout(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }
    } finally {
      await _tokenStorage.clearTokens();
    }
  }

  Future<OtpRequestResponse> requestPasswordReset({
    required String email,
  }) {
    return _remoteDataSource.requestPasswordReset(email: email);
  }

  Future<PasswordResetResponse> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _remoteDataSource.confirmPasswordReset(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  Future<bool> hasActiveSession() {
    return _tokenStorage.hasTokens();
  }

  Future<UserModel?> getCurrentUser() async {
    final accessToken = await _tokenStorage.readAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      return null;
    }

    return _remoteDataSource.getCurrentUser(
      accessToken: accessToken,
    );
  }
}
