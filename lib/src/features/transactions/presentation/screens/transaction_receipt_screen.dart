import 'dart:async';
import 'dart:ui';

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
      backgroundColor: const Color(0xFFF7F9FD),
      body: transaction == null
          ? const _MissingTransaction()
          : Stack(
              children: [
                const _ReceiptGradientBackground(),
                SafeArea(child: _ReceiptContent(transaction: transaction)),
                const Positioned(
                  left: 22,
                  right: 22,
                  bottom: 0,
                  child: SafeArea(child: _ReceiptDoneButton()),
                ),
              ],
            ),
    );
  }
}

class _ReceiptDoneButton extends StatelessWidget {
  const _ReceiptDoneButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        height: 56,
        child: FilledButton(
          onPressed: () => context.pop(),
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
        child: Stack(
          children: [
            Positioned(
              top: -160,
              left: -120,
              width: 360,
              height: 360,
              child: _BlurredOrb(color: const Color(0xFF53A7FF)),
            ),
            Positioned(
              top: 80,
              right: -160,
              width: 340,
              height: 340,
              child: _BlurredOrb(color: const Color(0xFF7C5CFF)),
            ),
            Positioned(
              bottom: -180,
              left: 20,
              width: 380,
              height: 380,
              child: _BlurredOrb(color: const Color(0xFF22C55E)),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 54, sigmaY: 54),
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: Colors.transparent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlurredOrb extends StatelessWidget {
  const _BlurredOrb({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.28),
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
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.96,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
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
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF111318).withValues(alpha: 0.08),
                blurRadius: 36,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TransactionSummarySurface(
                transaction: transaction,
                backgroundColor: Colors.white.withValues(alpha: 0.64),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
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
        ),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.68)),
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
        ),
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
