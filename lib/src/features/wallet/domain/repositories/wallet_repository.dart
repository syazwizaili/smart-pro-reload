import '../entities/wallet_balance.dart';

abstract interface class WalletRepository {
  Future<WalletBalance> getBalance();

  Future<void> saveBalance(WalletBalance balance);
}
