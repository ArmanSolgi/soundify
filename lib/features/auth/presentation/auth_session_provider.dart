import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/auth_repository_provider.dart';
import '../data/models/otp_request_response.dart';
import '../data/models/otp_verify_response.dart';
import '../data/models/password_reset_response.dart';
import '../data/models/register_response.dart';
import '../data/models/user_model.dart';

final authSessionProvider =
    AsyncNotifierProvider<AuthSessionController, UserModel?>(
  AuthSessionController.new,
);

final class AuthSessionController extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    final repository = ref.watch(authRepositoryProvider);

    final hasSession = await repository.hasActiveSession();

    if (!hasSession) {
      return null;
    }

    return repository.getCurrentUser();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);

      await repository.login(
        email: email,
        password: password,
      );

      return repository.getCurrentUser();
    });
  }

  Future<RegisterResponse> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) {
    return ref.read(authRepositoryProvider).register(
      email: email,
      username: username,
      password: password,
      displayName: displayName,
    );
  }

  Future<OtpRequestResponse> requestVerificationOtp({
    required String email,
  }) {
    return ref.read(authRepositoryProvider)
        .requestVerificationOtp(email: email);
  }

  Future<OtpVerifyResponse> verifyOtp({
    required String email,
    required String code,
  }) {
    return ref.read(authRepositoryProvider).verifyOtp(
      email: email,
      code: code,
    );
  }

  Future<OtpRequestResponse> requestPasswordReset({
    required String email,
  }) {
    return ref.read(authRepositoryProvider)
        .requestPasswordReset(email: email);
  }

  Future<PasswordResetResponse> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return ref.read(authRepositoryProvider).confirmPasswordReset(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  Future<void> refreshProfile() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).getCurrentUser(),
    );
  }

  Future<void> logout() async {
    final AuthRepository repository = ref.read(authRepositoryProvider);

    try {
      await repository.logout();
    } finally {
      state = const AsyncData(null);
    }
  }
}
