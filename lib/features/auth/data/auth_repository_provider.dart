import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/token_storage_provider.dart';
import 'auth_remote_data_source_provider.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  return AuthRepository(remoteDataSource, tokenStorage);
});
