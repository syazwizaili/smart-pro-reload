import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage_provider.dart';
import '../../../transactions/presentation/widgets/transactions_list_view.dart';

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
                  onPressed: () {},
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
            _DashboardBlueOrb(fade: _orbFade, slide: _orbSlide),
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

class _DashboardTabView extends StatelessWidget {
  const _DashboardTabView({super.key, required this.tab});

  final _DashboardTab tab;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (tab.title == 'Profile') {
      return const _ProfileMenuView();
    }

    if (tab.title == 'Transactions') {
      return const TransactionsListView();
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

class _DashboardBlueOrb extends StatelessWidget {
  const _DashboardBlueOrb({required this.fade, required this.slide});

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                final orbSize = width > height ? width * 1.35 : height * 0.92;

                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      top: -orbSize * 0.8,
                      left: (width - orbSize) / 2,
                      width: orbSize,
                      height: orbSize,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  center: const Alignment(0, -0.08),
                                  radius: 0.72,
                                  colors: [
                                    const Color.fromARGB(
                                      255,
                                      24,
                                      50,
                                      244,
                                    ).withValues(alpha: 0.98),
                                    const Color.fromARGB(
                                      255,
                                      5,
                                      56,
                                      241,
                                    ).withValues(alpha: 0.96),
                                    const Color(
                                      0xFF078BFF,
                                    ).withValues(alpha: 0.92),
                                    const Color.fromARGB(
                                      255,
                                      62,
                                      175,
                                      255,
                                    ).withValues(alpha: 0.8),
                                    const Color.fromARGB(
                                      255,
                                      68,
                                      155,
                                      255,
                                    ).withValues(alpha: 0),
                                  ],
                                  stops: const [0, 0.34, 0.58, 0.8, 1],
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                widthFactor: 0.92,
                                heightFactor: 0.55,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      center: Alignment.bottomCenter,
                                      radius: 0.8,
                                      colors: [
                                        const Color.fromARGB(
                                          255,
                                          139,
                                          180,
                                          255,
                                        ).withValues(alpha: 0.92),
                                        const Color.fromARGB(
                                          255,
                                          107,
                                          159,
                                          255,
                                        ).withValues(alpha: 0.62),
                                        const Color.fromARGB(
                                          255,
                                          58,
                                          125,
                                          248,
                                        ).withValues(alpha: 0),
                                      ],
                                      stops: const [0, 0.58, 1],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
