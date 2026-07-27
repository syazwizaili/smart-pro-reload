import '../domain/entities/transaction_record.dart';

final mockTransactions = <TransactionRecord>[
  TransactionRecord(
    id: 'txn_1008',
    reference: 'SPR-20260727-1008',
    kind: TransactionKind.walletReload,
    status: TransactionStatus.success,
    amount: 50,
    createdAt: DateTime(2026, 7, 27, 10, 18),
    paymentMethod: 'Online banking',
    description: 'Reload wallet balance',
    location: 'Smart Pro Laundry Demo',
  ),
  TransactionRecord(
    id: 'txn_1007',
    reference: 'SPR-20260726-1007',
    kind: TransactionKind.rfidReloadDeduct,
    status: TransactionStatus.success,
    amount: 12,
    createdAt: DateTime(2026, 7, 26, 20, 42),
    paymentMethod: 'Wallet balance',
    description: 'Reload RFID card ending 8421',
    location: 'Smart Pro Laundry Demo',
  ),
  TransactionRecord(
    id: 'txn_1006',
    reference: 'SPR-20260725-1006',
    kind: TransactionKind.walletReload,
    status: TransactionStatus.failed,
    amount: 30,
    createdAt: DateTime(2026, 7, 25, 14, 7),
    paymentMethod: 'Debit card',
    description: 'Reload wallet balance',
    location: 'Smart Pro Laundry Demo',
    failureReason: 'Payment authorization was declined.',
  ),
  TransactionRecord(
    id: 'txn_1005',
    reference: 'SPR-20260724-1005',
    kind: TransactionKind.rfidReloadDeduct,
    status: TransactionStatus.failed,
    amount: 8,
    createdAt: DateTime(2026, 7, 24, 9, 31),
    paymentMethod: 'Wallet balance',
    description: 'Reload RFID card ending 1194',
    location: 'Smart Pro Laundry Demo',
    failureReason: 'RFID card reader timed out.',
  ),
  TransactionRecord(
    id: 'txn_1004',
    reference: 'SPR-20260722-1004',
    kind: TransactionKind.walletReload,
    status: TransactionStatus.success,
    amount: 100,
    createdAt: DateTime(2026, 7, 22, 17, 55),
    paymentMethod: 'Online banking',
    description: 'Reload wallet balance',
    location: 'Smart Pro Laundry Demo',
  ),
];

TransactionRecord? findMockTransaction(String id) {
  for (final transaction in mockTransactions) {
    if (transaction.id == id) {
      return transaction;
    }
  }

  return null;
}
