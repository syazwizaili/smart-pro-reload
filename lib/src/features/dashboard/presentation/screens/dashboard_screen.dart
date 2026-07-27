import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/storage/local_storage_provider.dart';
import '../../../transactions/presentation/widgets/transactions_list_view.dart';
import '../../../wallet/domain/entities/wallet_balance.dart';
import '../../../wallet/presentation/providers/wallet_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  static const _accountStorageKey = 'onboarding.account';

  int _selectedIndex = 0;
  String? _name;
  late final AnimationController _orbController;
  late final Animation<double> _orbFade;
  late final Animation<Offset> _orbSlide;

  static const _tabs = [
    _DashboardTab(
      title: 'Main',
      subtitle: 'Wallet and laundry overview will appear here.',
      icon: FluentIcons.home,
    ),
    _DashboardTab(
      title: 'Transactions',
      subtitle: 'Reload transactions history will appear here.',
      icon: FluentIcons.receipt_text,
    ),
    _DashboardTab(
      title: 'Profile',
      subtitle: 'Profile settings will appear here.',
      icon: FluentIcons.profile,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _orbFade = CurvedAnimation(parent: _orbController, curve: Curves.easeOut);
    _orbSlide = Tween<Offset>(begin: const Offset(0, -0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _orbController, curve: Curves.easeOutCubic),
        );
    _orbController.forward();
    _loadAccountName();
  }

  @override
  void dispose() {
    _orbController.dispose();
    super.dispose();
  }

  Future<void> _loadAccountName() async {
    final account = await ref
        .read(localStorageProvider)
        .readJson(_accountStorageKey);

    if (!mounted) {
      return;
    }

    setState(() {
      _name = account?['name'] as String?;
    });
  }

  String get _appBarTitle {
    if (_selectedIndex == 0) {
      final name = _name?.trim();
      return name == null || name.isEmpty ? 'Welcome' : 'Welcome, $name';
    }

    return _tabs[_selectedIndex].title;
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tabs[_selectedIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: _selectedIndex == 0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          _appBarTitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF111318),
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: _selectedIndex == 0
            ? [
                IconButton(
                  onPressed: () => context.push('/notifications'),
                  icon: const Icon(FluentIcons.notification),
                  tooltip: 'Notifications',
                ),
                const SizedBox(width: 12),
              ]
            : null,
      ),
      body: Stack(
        children: [
          if (_selectedIndex == 0)
            _DashboardSoftBackground(fade: _orbFade, slide: _orbSlide),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              reverseDuration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeOut,
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: [...previousChildren, ?currentChild],
                );
              },
              child: _DashboardTabView(key: ValueKey(tab.title), tab: tab),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _DashboardBottomNav(
        selectedIndex: _selectedIndex,
        onSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          if (index == 0) {
            _orbController.forward(from: 0);
          }
        },
      ),
    );
  }
}

class _DashboardBottomNav extends StatelessWidget {
  const _DashboardBottomNav({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _DashboardNavItemData(
      label: 'Main',
      icon: FluentIcons.home,
      activeIcon: FluentIcons.home,
    ),
    _DashboardNavItemData(
      label: 'Transactions',
      icon: FluentIcons.receipt_text,
      activeIcon: FluentIcons.receipt_text,
    ),
    _DashboardNavItemData(
      label: 'Profile',
      icon: FluentIcons.profile,
      activeIcon: FluentIcons.profile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(22, 0, 22, 18),
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111318).withValues(alpha: 0.08),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var index = 0; index < _items.length; index++)
              _DashboardNavItem(
                item: _items[index],
                isSelected: selectedIndex == index,
                onTap: () => onSelected(index),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardNavItemData {
  const _DashboardNavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _DashboardNavItem extends StatelessWidget {
  const _DashboardNavItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _DashboardNavItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      width: isSelected ? 174 : 62,
      height: 48,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF171821) : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final canShowLabel = isSelected && constraints.maxWidth >= 150;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        key: ValueKey('${item.label}-$isSelected'),
                        size: 23,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF111318),
                      ),
                    ),
                    if (canShowLabel) ...[
                      const SizedBox(width: 10),
                      Flexible(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 220),
                          opacity: 1,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardTab {
  const _DashboardTab({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class _DashboardTabView extends ConsumerWidget {
  const _DashboardTabView({super.key, required this.tab});

  final _DashboardTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    if (tab.title == 'Profile') {
      return const _ProfileMenuView();
    }

    if (tab.title == 'Transactions') {
      return const TransactionsListView();
    }

    if (tab.title == 'Main') {
      final walletBalance = ref.watch(walletBalanceProvider);

      return _MainDashboardView(balance: walletBalance);
    }

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(tab.icon, size: 34, color: const Color(0xFF0B72FF)),
                const SizedBox(height: 18),
                Text(
                  tab.title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF111318),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tab.subtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF111318).withValues(alpha: 0.58),
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _MainDashboardView extends StatefulWidget {
  const _MainDashboardView({required this.balance});

  final AsyncValue<WalletBalance> balance;

  @override
  State<_MainDashboardView> createState() => _MainDashboardViewState();
}

class _MainDashboardViewState extends State<_MainDashboardView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 980),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant _MainDashboardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.balance.isLoading && !widget.balance.isLoading) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatPoints(int cents) {
    return (cents / 100).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final availableCents = widget.balance.maybeWhen(
      data: (value) => value.availableCents,
      orElse: () => 0,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 92, 24, 28),
      children: [
        _MainReveal(
          animation: _controller,
          interval: const Interval(0, 0.42, curve: Curves.easeOutCubic),
          child: Text(
            'Credit Balance',
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF111318).withValues(alpha: 0.54),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(height: 6),
        _MainReveal(
          animation: _controller,
          interval: const Interval(0.08, 0.52, curve: Curves.easeOutCubic),
          distance: 22,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: availableCents / 100),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Text(
                      value.toStringAsFixed(2),
                      style: textTheme.displayLarge?.copyWith(
                        color: const Color(0xFF111318),
                        fontSize: 62,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                        height: 0.98,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text(
                    'pts',
                    style: textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF111318).withValues(alpha: 0.56),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _MainReveal(
          animation: _controller,
          interval: const Interval(0.24, 0.66, curve: Curves.easeOutCubic),
          distance: 18,
          child: _ReloadAction(
            reloadAmount: widget.balance.maybeWhen(
              data: (value) => _formatPoints(value.reloadCents),
              orElse: () => '0.00',
            ),
          ),
        ),
        const SizedBox(height: 96),
        _MainReveal(
          animation: _controller,
          interval: const Interval(0.42, 0.78, curve: Curves.easeOutCubic),
          child: Text(
            'RFID Cards',
            style: textTheme.titleMedium?.copyWith(
              color: const Color(0xFF111318),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _MainReveal(
          animation: _controller,
          interval: const Interval(0.52, 1, curve: Curves.easeOutCubic),
          distance: 28,
          child: SizedBox(
            height: 178,
            child: Row(
              children: const [
                Expanded(flex: 7, child: _RfidCardPreview()),
                SizedBox(width: 12),
                Expanded(flex: 4, child: _AddRfidCardTile()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MainReveal extends StatelessWidget {
  const _MainReveal({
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

class _ReloadAction extends StatelessWidget {
  const _ReloadAction({required this.reloadAmount});

  final String reloadAmount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/reload'),
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: const Color(0xFF111318),
                    width: 1.6,
                  ),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Color(0xFF111318),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reload',
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF111318),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Last reload $reloadAmount',
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(
                            0xFF111318,
                          ).withValues(alpha: 0.48),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 1),
                        child: Text(
                          'pts',
                          style: textTheme.labelSmall?.copyWith(
                            color: const Color(
                              0xFF111318,
                            ).withValues(alpha: 0.42),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RfidCardPreview extends StatelessWidget {
  const _RfidCardPreview();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF171821), Color(0xFF303342)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111318).withValues(alpha: 0.18),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  FluentIcons.card,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const Spacer(),
              Text(
                'Active',
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF80F3B0),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            'Laundry RFID',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '8421  •  Balance 12.00 pts',
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.68),
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddRfidCardTile extends StatelessWidget {
  const _AddRfidCardTile();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.white.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.78)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E8FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Color(0xFF7C3AED),
                  size: 26,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Add RFID',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF111318),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuView extends StatelessWidget {
  const _ProfileMenuView();

  static const _mainItems = [
    _ProfileMenuItemData(title: 'Update profile', icon: FluentIcons.edit),
    _ProfileMenuItemData(
      title: 'Change phone number',
      icon: FluentIcons.call_calling,
    ),
    _ProfileMenuItemData(title: 'RFID cards', icon: FluentIcons.card),
  ];

  static const _settingsItems = [
    _ProfileMenuItemData(title: 'Notification', icon: FluentIcons.notification),
    _ProfileMenuItemData(title: 'Language', icon: FluentIcons.language_circle),
    _ProfileMenuItemData(title: 'Biometrics', icon: FluentIcons.finger_scan),
  ];

  static const _supportItems = [
    _ProfileMenuItemData(title: 'FAQ', icon: FluentIcons.message_question),
    _ProfileMenuItemData(
      title: 'Terms & Conditions',
      icon: FluentIcons.document_text,
    ),
    _ProfileMenuItemData(
      title: 'Privacy Policies',
      icon: FluentIcons.shield_security,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: const [
        _ProfileMenuSection(title: 'Main', items: _mainItems),
        SizedBox(height: 22),
        _ProfileMenuSection(title: 'Settings', items: _settingsItems),
        SizedBox(height: 22),
        _ProfileMenuSection(title: 'Supports', items: _supportItems),
        SizedBox(height: 28),
        _LogoutButton(),
      ],
    );
  }
}

class _ProfileMenuItemData {
  const _ProfileMenuItemData({required this.title, required this.icon});

  final String title;
  final IconData icon;
}

class _ProfileMenuSection extends StatelessWidget {
  const _ProfileMenuSection({required this.title, required this.items});

  final String title;
  final List<_ProfileMenuItemData> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: textTheme.bodySmall?.copyWith(
              color: const Color(0xFF111318).withValues(alpha: 0.48),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                _ProfileMenuTile(item: items[index]),
                if (index != items.length - 1)
                  Divider(
                    height: 1,
                    indent: 58,
                    color: const Color(0xFF111318).withValues(alpha: 0.06),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({required this.item});

  final _ProfileMenuItemData item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(item.icon, size: 21, color: const Color(0xFF111318)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  item.title,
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

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(FluentIcons.logout, size: 20),
        label: const Text('Logout'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFE5484D),
          side: const BorderSide(color: Color(0xFFFFD9DC)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

class _DashboardSoftBackground extends StatelessWidget {
  const _DashboardSoftBackground({required this.fade, required this.slide});

  final Animation<double> fade;
  final Animation<Offset> slide;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.95, -0.22),
                  radius: 1.12,
                  colors: [
                    Color(0x55B05CFF),
                    Color(0x2DFF6CB7),
                    Color(0x00FFFFFF),
                  ],
                  stops: [0, 0.45, 1],
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.74, 0.28),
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
        ),
      ),
    );
  }
}
