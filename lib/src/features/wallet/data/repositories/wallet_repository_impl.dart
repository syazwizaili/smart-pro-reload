import '../../domain/entities/wallet_balance.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_local_datasource.dart';
import '../models/wallet_balance_model.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl(this._localDatasource);

  final WalletLocalDatasource _localDatasource;

  @override
  Future<WalletBalance> getBalance() {
    return _localDatasource.getBalance();
  }

  @override
  Future<void> saveBalance(WalletBalance balance) {
    return _localDatasource.saveBalance(WalletBalanceModel.fromEntity(balance));
  }
}
