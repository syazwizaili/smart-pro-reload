import '../../domain/entities/wallet_balance.dart';

class WalletBalanceModel extends WalletBalance {
  const WalletBalanceModel({
    required super.availableCents,
    required super.reloadCents,
    required super.currencyCode,
    required super.updatedAt,
  });

  factory WalletBalanceModel.demo() {
    return WalletBalanceModel(
      availableCents: 2480,
      reloadCents: 1000,
      currencyCode: 'MYR',
      updatedAt: DateTime.now(),
    );
  }

  factory WalletBalanceModel.fromEntity(WalletBalance balance) {
    return WalletBalanceModel(
      availableCents: balance.availableCents,
      reloadCents: balance.reloadCents,
      currencyCode: balance.currencyCode,
      updatedAt: balance.updatedAt,
    );
  }

  factory WalletBalanceModel.fromJson(Map<String, Object?> json) {
    return WalletBalanceModel(
      availableCents: json['availableCents'] as int,
      reloadCents: json['reloadCents'] as int,
      currencyCode: json['currencyCode'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'availableCents': availableCents,
      'reloadCents': reloadCents,
      'currencyCode': currencyCode,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
