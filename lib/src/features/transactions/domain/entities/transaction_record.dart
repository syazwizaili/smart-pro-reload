enum TransactionKind { walletReload, rfidReloadDeduct }

enum TransactionStatus { success, failed, pending }

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.reference,
    required this.kind,
    required this.status,
    required this.amount,
    required this.createdAt,
    required this.paymentMethod,
    required this.description,
    required this.location,
    this.failureReason,
  });

  final String id;
  final String reference;
  final TransactionKind kind;
  final TransactionStatus status;
  final double amount;
  final DateTime createdAt;
  final String paymentMethod;
  final String description;
  final String location;
  final String? failureReason;

  bool get isCredit => kind == TransactionKind.walletReload;

  String get title {
    return switch (kind) {
      TransactionKind.walletReload => 'Wallet reload',
      TransactionKind.rfidReloadDeduct => 'RFID card reload',
    };
  }
}
