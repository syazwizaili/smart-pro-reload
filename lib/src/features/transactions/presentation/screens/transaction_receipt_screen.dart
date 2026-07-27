import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_transactions.dart';
import '../../domain/entities/transaction_record.dart';
import '../widgets/transactions_list_view.dart';

class TransactionReceiptScreen extends StatelessWidget {
  const TransactionReceiptScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final transaction = findMockTransaction(transactionId);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(FluentIcons.arrow_left_2),
          tooltip: 'Back',
        ),
        title: Text(
          'Receipt',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF111318),
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: transaction == null
          ? const _MissingTransaction()
          : _ReceiptContent(transaction: transaction),
    );
  }
}

class _ReceiptContent extends StatelessWidget {
  const _ReceiptContent({required this.transaction});

  final TransactionRecord transaction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = transaction.status.statusColor;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FB),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  transaction.status == TransactionStatus.failed
                      ? FluentIcons.close_circle
                      : FluentIcons.tick_circle,
                  color: statusColor,
                  size: 32,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                transaction.formattedAmount,
                style: textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF111318),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                transaction.status.label,
                style: textTheme.bodyMedium?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                transaction.title,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF111318).withValues(alpha: 0.58),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _ReceiptSection(
          rows: [
            _ReceiptRow(label: 'Reference', value: transaction.reference),
            _ReceiptRow(label: 'Date', value: transaction.formattedDate),
            _ReceiptRow(label: 'Type', value: transaction.title),
            _ReceiptRow(
              label: 'Payment method',
              value: transaction.paymentMethod,
            ),
            _ReceiptRow(label: 'Location', value: transaction.location),
            _ReceiptRow(label: 'Description', value: transaction.description),
            if (transaction.failureReason != null)
              _ReceiptRow(label: 'Reason', value: transaction.failureReason!),
          ],
        ),
      ],
    );
  }
}

class _ReceiptSection extends StatelessWidget {
  const _ReceiptSection({required this.rows});

  final List<_ReceiptRow> rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            rows[index],
            if (index != rows.length - 1)
              Divider(
                height: 1,
                color: const Color(0xFF111318).withValues(alpha: 0.06),
              ),
          ],
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: const Color(0xFF111318).withValues(alpha: 0.48),
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodySmall?.copyWith(
                color: const Color(0xFF111318),
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingTransaction extends StatelessWidget {
  const _MissingTransaction();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          'Transaction not found.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF111318),
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
