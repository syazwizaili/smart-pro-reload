import '../../../../shared/domain/usecase.dart';
import '../entities/wallet_balance.dart';
import '../repositories/wallet_repository.dart';

class GetWalletBalance implements UseCase<WalletBalance, NoParams> {
  const GetWalletBalance(this._repository);

  final WalletRepository _repository;

  @override
  Future<WalletBalance> call(NoParams input) {
    return _repository.getBalance();
  }
}
