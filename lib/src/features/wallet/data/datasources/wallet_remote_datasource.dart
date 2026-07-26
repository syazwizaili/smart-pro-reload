import '../models/wallet_balance_model.dart';

abstract interface class WalletRemoteDatasource {
  Future<WalletBalanceModel> getBalance();

  Future<void> saveBalance(WalletBalanceModel balance);
}

class WalletRemoteDatasourceImpl implements WalletRemoteDatasource {
  @override
  Future<WalletBalanceModel> getBalance() {
    throw UnimplementedError('Connect the wallet API when it is ready.');
  }

  @override
  Future<void> saveBalance(WalletBalanceModel balance) {
    throw UnimplementedError('Connect the wallet API when it is ready.');
  }
}
