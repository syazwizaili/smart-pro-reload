import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_transactions.dart';
import '../../domain/entities/transaction_record.dart';

class TransactionsListView extends StatefulWidget {
  const TransactionsListView({super.key});

  @override
  State<TransactionsListView> createState() => _TransactionsListViewState();
}

class _TransactionsListViewState extends State<TransactionsListView>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late final AnimationController _listController;
  _DateFilter _filter = _DateFilter.all;

  @override
  void initState() {
    super.initState();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..forward();
  }

  @override
  void dispose() {
    _listController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _refreshTransactions() {
    setState(() {});
    _listController.forward(from: 0);
  }

  List<TransactionRecord> get _filteredTransactions {
    final query = _searchController.text.trim().toLowerCase();
    final now = DateTime(2026, 7, 27);

    return mockTransactions.where((transaction) {
      final matchesSearch =
          query.isEmpty ||
          transaction.title.toLowerCase().contains(query) ||
          transaction.reference.toLowerCase().contains(query) ||
          transaction.description.toLowerCase().contains(query);
      final matchesDate = switch (_filter) {
        _DateFilter.all => true,
        _DateFilter.today => _isSameDay(transaction.createdAt, now),
        _DateFilter.week => transaction.createdAt.isAfter(
          now.subtract(const Duration(days: 7)),
        ),
      };

      return matchesSearch && matchesDate;
    }).toList();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _filteredTransactions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => _refreshTransactions(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search transactions',
            prefixIcon: const Icon(FluentIcons.search_normal),
            filled: true,
            fillColor: const Color(0xFFF4F6FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF0B72FF), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _DateFilterChip(
              label: 'All',
              isSelected: _filter == _DateFilter.all,
              onSelected: () {
                _filter = _DateFilter.all;
                _refreshTransactions();
              },
            ),
            _DateFilterChip(
              label: 'Today',
              isSelected: _filter == _DateFilter.today,
              onSelected: () {
                _filter = _DateFilter.today;
                _refreshTransactions();
              },
            ),
            _DateFilterChip(
              label: 'Last 7 days',
              isSelected: _filter == _DateFilter.week,
              onSelected: () {
                _filter = _DateFilter.week;
                _refreshTransactions();
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Transactions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: const Color(0xFF111318),
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 12),
        if (transactions.isEmpty)
          const _EmptyTransactions()
        else
          for (var index = 0; index < transactions.length; index++) ...[
            _AnimatedTransactionTile(
              animation: _listController,
              index: index,
              transaction: transactions[index],
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

enum _DateFilter { all, today, week }

class _DateFilterChip extends StatelessWidget {
  const _DateFilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: const Color(0xFF171821),
      backgroundColor: const Color(0xFFF4F6FA),
      labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: isSelected ? Colors.white : const Color(0xFF111318),
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _AnimatedTransactionTile extends StatelessWidget {
  const _AnimatedTransactionTile({
    required this.animation,
    required this.index,
    required this.transaction,
  });

  final Animation<double> animation;
  final int index;
  final TransactionRecord transaction;

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.09).clamp(0.0, 0.82).toDouble();
    final end = (start + 0.48).clamp(start + 0.01, 1.0).toDouble();

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final rawProgress = ((animation.value - start) / (end - start))
            .clamp(0.0, 1.0)
            .toDouble();
        final progress = Curves.easeOutCubic.transform(rawProgress);

        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - progress)),
            child: child,
          ),
        );
      },
      child: _TransactionTile(transaction: transaction),
    );
  }
}

class _TransactionTile extends StatefulWidget {
  const _TransactionTile({required this.transaction});

  final TransactionRecord transaction;

  @override
  State<_TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<_TransactionTile> {
  bool _isPressed = false;

  Future<void> _openTransaction() async {
    if (_isPressed) {
      return;
    }

    setState(() {
      _isPressed = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 120));

    if (mounted) {
      context.push('/transactions/${widget.transaction.id}');
      setState(() {
        _isPressed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      scale: _isPressed ? 0.975 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF0B72FF,
              ).withValues(alpha: _isPressed ? 0.12 : 0),
              blurRadius: _isPressed ? 24 : 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: TransactionSummarySurface(
          transaction: widget.transaction,
          onTap: _openTransaction,
        ),
      ),
    );
  }
}

class TransactionSummarySurface extends StatelessWidget {
  const TransactionSummarySurface({
    super.key,
    required this.transaction,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
    this.backgroundColor = const Color(0xFFF7F8FB),
  });

  final TransactionRecord transaction;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final statusColor = transaction.status.statusColor;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.bodyMedium,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: transaction.isCredit
                        ? const Color(0xFFE9F2FF)
                        : const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    transaction.isCredit
                        ? FluentIcons.wallet_add
                        : FluentIcons.card,
                    size: 22,
                    color: transaction.isCredit
                        ? const Color(0xFF0B72FF)
                        : const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF111318),
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${transaction.formattedDate} • ${transaction.reference}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(
                            0xFF111318,
                          ).withValues(alpha: 0.52),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      transaction.signedAmount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF111318),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      transaction.status.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'No transactions found.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF111318).withValues(alpha: 0.58),
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

extension TransactionPresentation on TransactionRecord {
  String get formattedAmount => 'RM ${amount.toStringAsFixed(2)}';

  String get signedAmount {
    final sign = isCredit ? '+' : '-';
    return '$sign$formattedAmount';
  }

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[createdAt.month - 1];
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');

    return '${createdAt.day} $month ${createdAt.year}, $hour:$minute';
  }
}

extension TransactionStatusPresentation on TransactionStatus {
  String get label {
    return switch (this) {
      TransactionStatus.success => 'Success',
      TransactionStatus.failed => 'Failed',
      TransactionStatus.pending => 'Pending',
    };
  }

  Color get statusColor {
    return switch (this) {
      TransactionStatus.success => const Color(0xFF16A34A),
      TransactionStatus.failed => const Color(0xFFE5484D),
      TransactionStatus.pending => const Color(0xFFF59E0B),
    };
  }
}
