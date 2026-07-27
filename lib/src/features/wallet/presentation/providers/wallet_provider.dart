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

final walletBalanceProvider =
    AsyncNotifierProvider<WalletBalanceNotifier, WalletBalance>(
      WalletBalanceNotifier.new,
    );

class WalletBalanceNotifier extends AsyncNotifier<WalletBalance> {
  @override
  Future<WalletBalance> build() {
    return ref.watch(getWalletBalanceProvider)(const NoParams());
  }

  Future<void> reload({required int creditCents}) async {
    final previous =
        state.maybeWhen<WalletBalance?>(
          data: (value) => value,
          orElse: () => null,
        ) ??
        await future;
    final next = previous.copyWith(
      availableCents: previous.availableCents + creditCents,
      reloadCents: creditCents,
      updatedAt: DateTime.now(),
    );

    state = AsyncData(next);
    await ref.read(saveWalletBalanceProvider)(next);
  }
}
