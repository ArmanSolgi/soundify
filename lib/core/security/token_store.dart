abstract interface class TokenStore {
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> readAccessToken();

  Future<String?> readRefreshToken();

  Future<bool> hasTokens();

  Future<void> clearTokens();
}
