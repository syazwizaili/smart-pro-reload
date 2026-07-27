import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../wallet/presentation/providers/wallet_provider.dart';

class ReloadScreen extends ConsumerStatefulWidget {
  const ReloadScreen({super.key});

  @override
  ConsumerState<ReloadScreen> createState() => _ReloadScreenState();
}

class _ReloadScreenState extends ConsumerState<ReloadScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final TextEditingController _customAmountController;
  late final FocusNode _customAmountFocusNode;
  late final ScrollController _scrollController;
  int _selectedIndex = 0;
  bool _isCustomAmount = false;
  bool _isProcessingPayment = false;

  static const _packages = [
    _ReloadPackage(amount: 100, bonusPercent: 10, totalPoints: 110),
    _ReloadPackage(amount: 50, bonusPercent: 6, totalPoints: 53),
    _ReloadPackage(amount: 20, bonusPercent: 5, totalPoints: 21),
    _ReloadPackage(amount: 10, bonusPercent: 5, totalPoints: 10.5),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 980),
    )..forward();
    _customAmountController = TextEditingController();
    _customAmountFocusNode = FocusNode();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _customAmountController.dispose();
    _customAmountFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showCustomAmount() {
    setState(() {
      _isCustomAmount = true;
    });
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 680),
      curve: Curves.easeOutQuart,
    );
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted) {
        _customAmountFocusNode.requestFocus();
      }
    });
  }

  void _closeReload() {
    if (_isProcessingPayment) {
      return;
    }

    if (_isCustomAmount) {
      setState(() {
        _isCustomAmount = false;
      });
      _customAmountFocusNode.unfocus();
      return;
    }

    context.pop();
  }

  Future<void> _pay() async {
    if (_isProcessingPayment) {
      return;
    }

    final creditCents = _reloadCreditCents;
    if (creditCents <= 0) {
      return;
    }

    setState(() {
      _isProcessingPayment = true;
    });
    _customAmountFocusNode.unfocus();

    await Future<void>.delayed(const Duration(seconds: 3));

    await ref
        .read(walletBalanceProvider.notifier)
        .reload(creditCents: creditCents);

    if (mounted) {
      context.go('/transactions/txn_1004?done=/dashboard');
    }
  }

  int get _reloadCreditCents {
    if (_isCustomAmount) {
      final parsed = double.tryParse(_customAmountController.text.trim());
      if (parsed == null) {
        return 0;
      }

      return (parsed * 100).round();
    }

    return (_packages[_selectedIndex].totalPoints * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final selectedPackage = _packages[_selectedIndex];
    final paymentLabel = _isCustomAmount
        ? _customAmountController.text.trim()
        : selectedPackage.amountLabel;
    final topInset = MediaQuery.paddingOf(context).top;
    const appBarHeight = 72.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const _ReloadGradientBackground(),
          Positioned.fill(
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                22,
                topInset + appBarHeight + 20,
                22,
                118,
              ),
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 720),
                  reverseDuration: const Duration(milliseconds: 520),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final isCustomAmount =
                        child.key == const ValueKey('custom-reload-amount');
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: isCustomAmount
                          ? Curves.easeOutQuart
                          : Curves.easeOutCubic,
                      reverseCurve: Curves.easeInCubic,
                    );
                    final beginOffset = isCustomAmount
                        ? const Offset(0, 0.36)
                        : const Offset(0, -0.02);

                    return FadeTransition(
                      opacity: curved,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: beginOffset,
                          end: Offset.zero,
                        ).animate(curved),
                        child: child,
                      ),
                    );
                  },
                  child: _isCustomAmount
                      ? _CustomReloadAmountForm(
                          key: const ValueKey('custom-reload-amount'),
                          controller: _customAmountController,
                          focusNode: _customAmountFocusNode,
                          onChanged: () => setState(() {}),
                        )
                      : _ReloadPackageList(
                          key: const ValueKey('reload-package-list'),
                          animation: _controller,
                          packages: _packages,
                          selectedIndex: _selectedIndex,
                          onPackageSelected: (index) {
                            setState(() {
                              _selectedIndex = index;
                            });
                          },
                          onCustomAmountTap: _showCustomAmount,
                        ),
                ),
              ],
            ),
          ),
          _PinnedReloadAppBar(
            topInset: topInset,
            animation: _controller,
            onClose: _closeReload,
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 0,
            child: SafeArea(
              child: _ReloadBottomButton(
                amountLabel: paymentLabel,
                isProcessing: _isProcessingPayment,
                onPressed: _pay,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinnedReloadAppBar extends StatelessWidget {
  const _PinnedReloadAppBar({
    required this.topInset,
    required this.animation,
    required this.onClose,
  });

  final double topInset;
  final Animation<double> animation;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.86),
              Colors.white.withValues(alpha: 0.72),
              Colors.white.withValues(alpha: 0),
            ],
            stops: const [0, 0.72, 1],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, topInset + 14, 22, 18),
          child: _ReloadReveal(
            animation: animation,
            interval: const Interval(0, 0.32, curve: Curves.easeOutCubic),
            child: _ReloadHeader(onClose: onClose),
          ),
        ),
      ),
    );
  }
}

class _ReloadPackageList extends StatelessWidget {
  const _ReloadPackageList({
    super.key,
    required this.animation,
    required this.packages,
    required this.selectedIndex,
    required this.onPackageSelected,
    required this.onCustomAmountTap,
  });

  final Animation<double> animation;
  final List<_ReloadPackage> packages;
  final int selectedIndex;
  final ValueChanged<int> onPackageSelected;
  final VoidCallback onCustomAmountTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ReloadReveal(
          animation: animation,
          interval: const Interval(0.12, 0.44, curve: Curves.easeOutCubic),
          child: Text(
            'Choose reload package',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF111318),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              height: 1.08,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _ReloadReveal(
          animation: animation,
          interval: const Interval(0.2, 0.52, curve: Curves.easeOutCubic),
          child: Text(
            'Pay in RM and receive points in your laundry wallet. Demo payment will be connected later.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFF111318).withValues(alpha: 0.58),
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              height: 1.32,
            ),
          ),
        ),
        const SizedBox(height: 24),
        for (var index = 0; index < packages.length; index++) ...[
          _ReloadReveal(
            animation: animation,
            interval: Interval(
              0.28 + (index * 0.08),
              0.72 + (index * 0.06),
              curve: Curves.easeOutCubic,
            ),
            distance: 24,
            child: _ReloadPackageTile(
              package: packages[index],
              isSelected: selectedIndex == index,
              isPopular: index == 0,
              onTap: () => onPackageSelected(index),
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 6),
        _ReloadReveal(
          animation: animation,
          interval: const Interval(0.66, 0.94, curve: Curves.easeOutCubic),
          child: _CustomAmountTile(onTap: onCustomAmountTap),
        ),
        const SizedBox(height: 18),
        _ReloadReveal(
          animation: animation,
          interval: const Interval(0.74, 1, curve: Curves.easeOutCubic),
          child: const _SecurePaymentNote(),
        ),
      ],
    );
  }
}

class _ReloadGradientBackground extends StatelessWidget {
  const _ReloadGradientBackground();

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.95, -0.24),
              radius: 1.12,
              colors: [Color(0x55B05CFF), Color(0x2DFF6CB7), Color(0x00FFFFFF)],
              stops: [0, 0.45, 1],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.78, 0.34),
                radius: 0.9,
                colors: [
                  Color(0x42FF8F70),
                  Color(0x228B5CF6),
                  Color(0x00FFFFFF),
                ],
                stops: [0, 0.52, 1],
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0x00FFFFFF),
                    Color(0xFFFFFFFF),
                  ],
                  stops: [0, 0.52, 1],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReloadHeader extends StatelessWidget {
  const _ReloadHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: onClose,
          icon: const Icon(FluentIcons.arrow_left_2, size: 20),
          tooltip: 'Back',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.82),
            foregroundColor: const Color(0xFF111318),
          ),
        ),
        const Spacer(),
        Text(
          'Reload',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF111318),
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const Spacer(),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _ReloadPackageTile extends StatelessWidget {
  const _ReloadPackageTile({
    required this.package,
    required this.isSelected,
    required this.isPopular,
    required this.onTap,
  });

  final _ReloadPackage package;
  final bool isSelected;
  final bool isPopular;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = isSelected
        ? const Color(0xFF7C3AED)
        : const Color(0xFF111318);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isSelected ? 0.9 : 0.72),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF7C3AED)
                  : Colors.white.withValues(alpha: 0.78),
              width: isSelected ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFF111318,
                ).withValues(alpha: isSelected ? 0.08 : 0.04),
                blurRadius: isSelected ? 28 : 18,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isPopular) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF111318),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Most popular',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            'Reload RM${package.amountLabel}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: const Color(0xFF111318),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0,
                                ),
                          ),
                          const SizedBox(height: 0),
                          Text(
                            'Get ${package.totalPointsLabel} pts credit',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(
                                    0xFF111318,
                                  ).withValues(alpha: 0.56),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : FluentIcons.arrow_right_3,
                      color: isSelected
                          ? const Color(0xFF7C3AED)
                          : const Color(0xFF9EA3AF),
                      size: isSelected ? 22 : 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 50,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: isSelected ? 0.14 : 0.1),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Text(
              'Saved ${package.bonusPercent}%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomReloadAmountForm extends StatelessWidget {
  const _CustomReloadAmountForm({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 58),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Enter your reload amount',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF111318),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 28),
          _CenteredAmountInput(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
          ),
          const SizedBox(height: 28),
          _AmountKeypad(
            onValueTap: _appendAmountValue,
            onBackspaceTap: _removeAmountValue,
          ),
          const SizedBox(height: 18),
          const _SecurePaymentNote(),
        ],
      ),
    );
  }

  void _appendAmountValue(String value) {
    final current = controller.text;

    if (value == '.' && current.contains('.')) {
      return;
    }

    final next = '$current$value';
    final decimalIndex = next.indexOf('.');
    if (decimalIndex >= 0 && next.length - decimalIndex > 3) {
      return;
    }

    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    onChanged();
  }

  void _removeAmountValue() {
    final current = controller.text;
    if (current.isEmpty) {
      return;
    }

    final next = current.substring(0, current.length - 1);
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    onChanged();
  }
}

class _CenteredAmountInput extends StatelessWidget {
  const _CenteredAmountInput({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.displayMedium?.copyWith(
      color: const Color(0xFF111318),
      fontWeight: FontWeight.w900,
      letterSpacing: 0,
      height: 1,
    );
    final hintStyle = textStyle?.copyWith(
      color: const Color(0xFF111318).withValues(alpha: 0.24),
    );

    return SizedBox(
      width: double.infinity,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        readOnly: true,
        showCursor: true,
        onChanged: (_) => onChanged(),
        textAlign: TextAlign.center,
        style: textStyle,
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isCollapsed: true,
          hintText: '0.00',
          hintStyle: hintStyle,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _AmountKeypad extends StatelessWidget {
  const _AmountKeypad({required this.onValueTap, required this.onBackspaceTap});

  final ValueChanged<String> onValueTap;
  final VoidCallback onBackspaceTap;

  @override
  Widget build(BuildContext context) {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', 'backspace'],
    ];

    return Column(
      children: [
        for (final row in keys) ...[
          Row(
            children: [
              for (final key in row) ...[
                Expanded(
                  child: _AmountKey(
                    value: key,
                    onTap: key == 'backspace'
                        ? onBackspaceTap
                        : () => onValueTap(key),
                  ),
                ),
                if (key != row.last) const SizedBox(width: 12),
              ],
            ],
          ),
          if (row != keys.last) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _AmountKey extends StatelessWidget {
  const _AmountKey({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBackspace = value == 'backspace';

    return SizedBox(
      height: 42,
      child: Material(
        color: Colors.white.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: isBackspace
                ? const Icon(
                    Icons.backspace_outlined,
                    color: Color(0xFF111318),
                    size: 22,
                  )
                : Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF111318),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CustomAmountTile extends StatelessWidget {
  const _CustomAmountTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.68),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          child: Row(
            children: [
              const Icon(FluentIcons.edit, size: 20, color: Color(0xFF111318)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Enter custom amount',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF111318),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
              const Icon(
                FluentIcons.arrow_right_3,
                size: 18,
                color: Color(0xFF9EA3AF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecurePaymentNote extends StatelessWidget {
  const _SecurePaymentNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(FluentIcons.shield_tick, size: 18, color: Color(0xFF16A34A)),
        const SizedBox(width: 8),
        Text(
          'Secure demo payment',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFF111318).withValues(alpha: 0.54),
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _ReloadBottomButton extends StatelessWidget {
  const _ReloadBottomButton({
    required this.amountLabel,
    required this.isProcessing,
    required this.onPressed,
  });

  final String amountLabel;
  final bool isProcessing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final hasAmount = amountLabel.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedAlign(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeInOutCubic,
              width: isProcessing ? 56 : constraints.maxWidth,
              height: 56,
              child: FilledButton(
                onPressed: isProcessing ? null : onPressed,
                style: FilledButton.styleFrom(
                  disabledBackgroundColor: const Color(0xFF111318),
                  backgroundColor: const Color(0xFF111318),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: isProcessing
                      ? const SizedBox(
                          key: ValueKey('reload-payment-spinner'),
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          hasAmount ? 'Pay RM$amountLabel' : 'Pay',
                          key: const ValueKey('reload-payment-label'),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReloadReveal extends StatelessWidget {
  const _ReloadReveal({
    required this.animation,
    required this.interval,
    required this.child,
    this.distance = 16,
  });

  final Animation<double> animation;
  final Curve interval;
  final Widget child;
  final double distance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final progress = interval.transform(animation.value);

        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, distance * (1 - progress)),
            child: child,
          ),
        );
      },
    );
  }
}

class _ReloadPackage {
  const _ReloadPackage({
    required this.amount,
    required this.bonusPercent,
    required this.totalPoints,
  });

  final num amount;
  final int bonusPercent;
  final num totalPoints;

  String get amountLabel => _formatNumber(amount);

  String get totalPointsLabel => _formatNumber(totalPoints);

  String _formatNumber(num value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2);
  }
}
