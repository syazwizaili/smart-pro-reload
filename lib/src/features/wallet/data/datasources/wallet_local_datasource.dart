import '../../../../core/storage/local_storage.dart';
import '../models/wallet_balance_model.dart';

abstract interface class WalletLocalDatasource {
  Future<WalletBalanceModel> getBalance();

  Future<void> saveBalance(WalletBalanceModel balance);
}

class WalletLocalDatasourceImpl implements WalletLocalDatasource {
  WalletLocalDatasourceImpl(this._storage);

  static const _walletBalanceKey = 'wallet.balance';

  final LocalStorage _storage;

  @override
  Future<WalletBalanceModel> getBalance() async {
    final json = await _storage.readJson(_walletBalanceKey);
    if (json == null) {
      return WalletBalanceModel.demo();
    }
    return WalletBalanceModel.fromJson(json);
  }

  @override
  Future<void> saveBalance(WalletBalanceModel balance) {
    return _storage.writeJson(_walletBalanceKey, balance.toJson());
  }
}
