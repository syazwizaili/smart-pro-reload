import '../../../../shared/domain/usecase.dart';
import '../entities/wallet_balance.dart';
import '../repositories/wallet_repository.dart';

class SaveWalletBalance implements UseCase<void, WalletBalance> {
  const SaveWalletBalance(this._repository);

  final WalletRepository _repository;

  @override
  Future<void> call(WalletBalance input) {
    return _repository.saveBalance(input);
  }
}
