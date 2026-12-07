import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../security/token_storage_provider.dart';
import 'api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);

  final client = ApiClient(
    tokenStorage: tokenStorage,
  );

  ref.onDispose(() {
    client.close();
  });

  return client;
});
