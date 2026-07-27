import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_transactions.dart';
import '../../domain/entities/transaction_record.dart';
import '../widgets/transactions_list_view.dart';

class TransactionReceiptScreen extends StatelessWidget {
  const TransactionReceiptScreen({
    super.key,
    required this.transactionId,
    this.doneLocation,
  });

  final String transactionId;
  final String? doneLocation;

  @override
  Widget build(BuildContext context) {
    final transaction = findMockTransaction(transactionId);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FD),
      body: transaction == null
          ? const _MissingTransaction()
          : Stack(
              children: [
                const _ReceiptGradientBackground(),
                SafeArea(child: _ReceiptContent(transaction: transaction)),
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: 0,
                  child: SafeArea(
                    child: _ReceiptDoneButton(doneLocation: doneLocation),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ReceiptDoneButton extends StatelessWidget {
  const _ReceiptDoneButton({required this.doneLocation});

  final String? doneLocation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        height: 56,
        child: FilledButton(
          onPressed: () {
            final target = doneLocation;
            if (target == null || target.isEmpty) {
              context.pop();
              return;
            }

            context.go(target);
          },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF111318),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          child: const Text('Done'),
        ),
      ),
    );
  }
}

class _ReceiptGradientBackground extends StatelessWidget {
  const _ReceiptGradientBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.78, -1.05),
              radius: 1.08,
              colors: [
                const Color(0xFF53A7FF).withValues(alpha: 0.34),
                const Color(0xFF7C5CFF).withValues(alpha: 0.16),
                const Color(0xFFF7F9FD).withValues(alpha: 0),
              ],
              stops: const [0, 0.42, 1],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.88, 1.04),
                radius: 1.02,
                colors: [
                  const Color(0xFF22C55E).withValues(alpha: 0.2),
                  const Color(0xFFF7F9FD).withValues(alpha: 0),
                ],
                stops: const [0, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptContent extends StatelessWidget {
  const _ReceiptContent({required this.transaction});

  final TransactionRecord transaction;

  @override
  Widget build(BuildContext context) {
    final statusColor = transaction.status.statusColor;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 42, 22, 112),
      children: [
        _ReceiptReveal(
          delay: const Duration(milliseconds: 40),
          child: _ReceiptHeaderCard(
            transaction: transaction,
            statusColor: statusColor,
          ),
        ),
        const SizedBox(height: 18),
        _ReceiptReveal(
          delay: const Duration(milliseconds: 130),
          child: _ReceiptSection(
            title: 'Transaction Details',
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
            ],
          ),
        ),
        if (transaction.failureReason != null) ...[
          const SizedBox(height: 18),
          _ReceiptReveal(
            delay: const Duration(milliseconds: 220),
            child: _FailureReasonCard(reason: transaction.failureReason!),
          ),
        ],
      ],
    );
  }
}

class _ReceiptReveal extends StatefulWidget {
  const _ReceiptReveal({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  State<_ReceiptReveal> createState() => _ReceiptRevealState();
}

class _ReceiptRevealState extends State<_ReceiptReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _timer = Timer(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

class _ReceiptHeaderCard extends StatelessWidget {
  const _ReceiptHeaderCard({
    required this.transaction,
    required this.statusColor,
  });

  final TransactionRecord transaction;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.82)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111318).withValues(alpha: 0.07),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TransactionSummarySurface(
            transaction: transaction,
            backgroundColor: Colors.white.withValues(alpha: 0.72),
            borderRadius: 20,
            padding: const EdgeInsets.all(16),
          ),
          const SizedBox(height: 22),
          Text(
            transaction.formattedAmount,
            textAlign: TextAlign.center,
            style: textTheme.displaySmall?.copyWith(
              color: const Color(0xFF111318),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            transaction.title,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: const Color(0xFF111318).withValues(alpha: 0.58),
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    transaction.status == TransactionStatus.failed
                        ? FluentIcons.close_circle
                        : FluentIcons.tick_circle,
                    color: statusColor,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    transaction.status.label,
                    style: textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptSection extends StatelessWidget {
  const _ReceiptSection({required this.title, required this.rows});

  final String title;
  final List<_ReceiptRow> rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.78)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF111318).withValues(alpha: 0.52),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
          for (var index = 0; index < rows.length; index++) ...[
            rows[index],
            if (index != rows.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: const Color(0xFF111318).withValues(alpha: 0.06),
              ),
          ],
        ],
      ),
    );
  }
}

class _FailureReasonCard extends StatelessWidget {
  const _FailureReasonCard({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFD9DC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            FluentIcons.info_circle,
            color: Color(0xFFE5484D),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              reason,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFFE5484D),
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
                height: 1.35,
              ),
            ),
          ),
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
