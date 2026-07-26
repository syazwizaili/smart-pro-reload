import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage_provider.dart';
import '../../../../shared/domain/usecase.dart';
import '../../data/datasources/wallet_local_datasource.dart';
import '../../data/repositories/wallet_repository_impl.dart';
import '../../domain/entities/wallet_balance.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/usecases/get_wallet_balance.dart';
import '../../domain/usecases/save_wallet_balance.dart';

final walletLocalDatasourceProvider = Provider<WalletLocalDatasource>((ref) {
  return WalletLocalDatasourceImpl(ref.watch(localStorageProvider));
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepositoryImpl(ref.watch(walletLocalDatasourceProvider));
});

final getWalletBalanceProvider = Provider<GetWalletBalance>((ref) {
  return GetWalletBalance(ref.watch(walletRepositoryProvider));
});

final saveWalletBalanceProvider = Provider<SaveWalletBalance>((ref) {
  return SaveWalletBalance(ref.watch(walletRepositoryProvider));
});

final walletBalanceProvider = FutureProvider<WalletBalance>((ref) {
  return ref.watch(getWalletBalanceProvider)(const NoParams());
});
