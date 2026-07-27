import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/storage/local_storage_provider.dart';

class PhoneNumberScreen extends ConsumerStatefulWidget {
  const PhoneNumberScreen({super.key});

  @override
  ConsumerState<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends ConsumerState<PhoneNumberScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _accountStorageKey = 'onboarding.account';

  late final AnimationController _controller;
  late final AnimationController _warmGradientController;
  late final Animation<double> _gradientTravel;
  late final Animation<double> _gradientWarmth;
  late final Animation<Color?> _labelColor;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final FocusNode _phoneFocusNode;
  final List<Timer> _dockTimers = [];
  double _largestContentHeight = 0;
  bool _isInputFocused = false;
  bool _isCreatingAccount = false;

  @override
  void initState() {
    super.initState();

    _phoneFocusNode = FocusNode();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _warmGradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _gradientTravel = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.78, curve: Curves.easeOutCubic),
    );
    _gradientWarmth = CurvedAnimation(
      parent: _warmGradientController,
      curve: Curves.easeInOutCubic,
    );
    _labelColor = ColorTween(begin: const Color(0xFF111318), end: Colors.white)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.46, 0.78, curve: Curves.easeOut),
          ),
        );
    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 1, curve: Curves.easeOut),
    );
    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.48, 1, curve: Curves.easeOutCubic),
          ),
        );

    WidgetsBinding.instance.addObserver(this);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          mounted &&
          !_isCreatingAccount) {
        _phoneFocusNode.requestFocus();
      }
    });
    _controller.forward();
    _phoneFocusNode.addListener(_handlePhoneFocusChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clearDockTimers();
    _phoneFocusNode.removeListener(_handlePhoneFocusChanged);
    _phoneFocusNode.dispose();
    _warmGradientController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    _refreshInputDock();
  }

  void _handlePhoneFocusChanged() {
    _setInputFocused(_phoneFocusNode.hasFocus);
  }

  void _setInputFocused(bool isFocused) {
    if (!mounted || _isCreatingAccount || _isInputFocused == isFocused) {
      return;
    }

    setState(() {
      _isInputFocused = isFocused;
    });

    if (isFocused) {
      _settleInputDock();
    }
  }

  void _refreshInputDock() {
    if (!mounted || _isCreatingAccount || !_isInputFocused) {
      return;
    }

    setState(() {});
  }

  void _settleInputDock() {
    _clearDockTimers();
    _refreshInputDock();
    _dockTimers
      ..add(Timer(const Duration(milliseconds: 180), _refreshInputDock))
      ..add(Timer(const Duration(milliseconds: 420), _refreshInputDock));
  }

  void _clearDockTimers() {
    for (final timer in _dockTimers) {
      timer.cancel();
    }
    _dockTimers.clear();
  }

  Future<void> _createAccount({
    required String phoneNumber,
    required String name,
  }) async {
    if (_isCreatingAccount) {
      return;
    }

    setState(() {
      _isCreatingAccount = true;
      _isInputFocused = false;
    });
    FocusScope.of(context).unfocus();

    await ref.read(localStorageProvider).writeJson(_accountStorageKey, {
      'phoneNumber': phoneNumber,
      'name': name,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await _warmGradientController.forward(from: 0);

    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          _TopGradientOrb(animation: _gradientTravel, warmth: _gradientWarmth),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 18,
                  left: 28,
                  child: AnimatedBuilder(
                    animation: _labelColor,
                    builder: (context, child) {
                      return Text(
                        'Smart Pro',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _labelColor.value,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0,
                        ),
                      );
                    },
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxHeight > _largestContentHeight) {
                      _largestContentHeight = constraints.maxHeight;
                    }

                    final keyboardHeight = MediaQuery.viewInsetsOf(
                      context,
                    ).bottom;
                    final isKeyboardVisible = keyboardHeight > 0;
                    final didViewportShrink =
                        _largestContentHeight - constraints.maxHeight > 120;
                    final shouldDockInput =
                        isKeyboardVisible || didViewportShrink;
                    final centeredOffset = (constraints.maxHeight * 0.5) - 110;
                    final dockedBottomOffset = kIsWeb
                        ? 18.0
                        : keyboardHeight + 18;
                    final bottomOffset = shouldDockInput
                        ? dockedBottomOffset
                        : centeredOffset;
                    final maxBottom = constraints.maxHeight > 42
                        ? constraints.maxHeight - 24
                        : 18;
                    final clampedBottom = bottomOffset
                        .clamp(18.0, maxBottom)
                        .toDouble();

                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 520),
                          curve: Curves.easeOutCubic,
                          left: 0,
                          right: 0,
                          bottom: clampedBottom,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 430),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                child: FadeTransition(
                                  opacity: _contentFade,
                                  child: SlideTransition(
                                    position: _contentSlide,
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 520,
                                      ),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeOutCubic,
                                      child: _isCreatingAccount
                                          ? _CreatingAccountIndicator(
                                              key: ValueKey('creating-account'),
                                              animation:
                                                  _warmGradientController,
                                            )
                                          : _PhoneNumberForm(
                                              key: const ValueKey(
                                                'phone-number-form',
                                              ),
                                              phoneFocusNode: _phoneFocusNode,
                                              onInputFocusChanged:
                                                  _setInputFocused,
                                              onSubmit: _createAccount,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopGradientOrb extends StatelessWidget {
  const _TopGradientOrb({required this.animation, required this.warmth});

  final Animation<double> animation;
  final Animation<double> warmth;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final orbSize = width > height ? width * 1.35 : height * 0.92;
            final startTop = height + (orbSize * 0.12);
            final endTop = -orbSize * 0.8;

            return AnimatedBuilder(
              animation: Listenable.merge([animation, warmth]),
              builder: (context, child) {
                final top = startTop + ((endTop - startTop) * animation.value);

                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      top: top,
                      left: (width - orbSize) / 2,
                      width: orbSize,
                      height: orbSize,
                      child: _SoftBlueOrb(warmth: warmth.value),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SoftBlueOrb extends StatelessWidget {
  const _SoftBlueOrb({required this.warmth});

  final double warmth;

  Color _phaseColor(Color blue, Color orange, Color green) {
    if (warmth <= 0.72) {
      return Color.lerp(blue, orange, warmth / 0.72)!;
    }

    return Color.lerp(orange, green, (warmth - 0.72) / 0.28)!;
  }

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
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
                  _phaseColor(
                    const Color.fromARGB(255, 24, 50, 244),
                    const Color(0xFFFF3D00),
                    const Color(0xFF12B76A),
                  ).withValues(alpha: 0.98),
                  _phaseColor(
                    const Color.fromARGB(255, 5, 56, 241),
                    const Color(0xFFFF6D00),
                    const Color(0xFF22C55E),
                  ).withValues(alpha: 0.96),
                  _phaseColor(
                    const Color(0xFF078BFF),
                    const Color(0xFFFF9F1C),
                    const Color(0xFF34D399),
                  ).withValues(alpha: 0.92),
                  _phaseColor(
                    const Color.fromARGB(255, 62, 175, 255),
                    const Color(0xFFFFC15E),
                    const Color(0xFF86EFAC),
                  ).withValues(alpha: 0.8),
                  _phaseColor(
                    const Color.fromARGB(255, 68, 155, 255),
                    const Color(0xFFFFE0A3),
                    const Color(0xFFBBF7D0),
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
                      _phaseColor(
                        const Color.fromARGB(255, 139, 180, 255),
                        const Color(0xFFFF7A18),
                        const Color(0xFF16A34A),
                      ).withValues(alpha: 0.92),
                      _phaseColor(
                        const Color.fromARGB(255, 107, 159, 255),
                        const Color(0xFFFFA726),
                        const Color(0xFF4ADE80),
                      ).withValues(alpha: 0.62),
                      _phaseColor(
                        const Color.fromARGB(255, 58, 125, 248),
                        const Color(0xFFFFCC80),
                        const Color(0xFFBBF7D0),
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
    );
  }
}

class _PhoneNumberForm extends StatefulWidget {
  const _PhoneNumberForm({
    super.key,
    required this.phoneFocusNode,
    required this.onInputFocusChanged,
    required this.onSubmit,
  });

  final FocusNode phoneFocusNode;
  final ValueChanged<bool> onInputFocusChanged;
  final Future<void> Function({
    required String phoneNumber,
    required String name,
  })
  onSubmit;

  @override
  State<_PhoneNumberForm> createState() => _PhoneNumberFormState();
}

class _PhoneNumberFormState extends State<_PhoneNumberForm>
    with TickerProviderStateMixin {
  late final TextEditingController _phoneController;
  late final TextEditingController _nameController;
  late final AnimationController _buttonController;
  late final AnimationController _nameButtonController;
  late final AnimationController _nameStepController;
  late final FocusNode _nameFocusNode;
  bool _isNameStep = false;

  @override
  void initState() {
    super.initState();

    _phoneController = TextEditingController()..addListener(_onPhoneChanged);
    _nameController = TextEditingController()..addListener(_onNameChanged);
    _nameFocusNode = FocusNode()..addListener(_notifyInputFocusChanged);
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _nameButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _nameStepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _phoneController
      ..removeListener(_onPhoneChanged)
      ..dispose();
    _nameController
      ..removeListener(_onNameChanged)
      ..dispose();
    _nameFocusNode.removeListener(_notifyInputFocusChanged);
    _nameFocusNode.dispose();
    _buttonController.dispose();
    _nameButtonController.dispose();
    _nameStepController.dispose();
    super.dispose();
  }

  void _notifyInputFocusChanged() {
    widget.onInputFocusChanged(
      widget.phoneFocusNode.hasFocus || _nameFocusNode.hasFocus,
    );
  }

  void _onPhoneChanged() {
    final digitCount = _phoneController.text
        .replaceAll(RegExp(r'\D'), '')
        .length;

    if (digitCount >= 5 &&
        _buttonController.status == AnimationStatus.dismissed) {
      _buttonController.forward();
    } else if (digitCount < 5 &&
        _buttonController.status != AnimationStatus.dismissed) {
      _buttonController.reverse();
    }
  }

  void _onNameChanged() {
    final hasName = _nameController.text.trim().length >= 2;

    if (hasName && _nameButtonController.status == AnimationStatus.dismissed) {
      _nameButtonController.forward();
    } else if (!hasName &&
        _nameButtonController.status != AnimationStatus.dismissed) {
      _nameButtonController.reverse();
    }
  }

  void _continueToName() {
    if (_isNameStep) {
      return;
    }

    setState(() {
      _isNameStep = true;
    });
    widget.phoneFocusNode.unfocus();
    widget.onInputFocusChanged(true);
    _nameStepController.forward(from: 0).whenComplete(() {
      if (mounted) {
        widget.onInputFocusChanged(true);
        _nameFocusNode.requestFocus();
      }
    });
  }

  void _editPhone() {
    setState(() {
      _isNameStep = false;
    });
    _nameStepController.reset();
    _buttonController.value = 1;
    _nameButtonController.reset();
    _nameFocusNode.unfocus();
    widget.onInputFocusChanged(true);
    widget.phoneFocusNode.requestFocus();
  }

  Future<void> _submitName() {
    return widget.onSubmit(
      phoneNumber: '+60 ${_phoneController.text}',
      name: _nameController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedSize(
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (!_isNameStep) ...[
            Text(
              'Enter your phone number',
              textAlign: TextAlign.start,
              style: textTheme.bodyMedium?.copyWith(
                color: const Color.fromARGB(255, 84, 85, 89),
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              focusNode: widget.phoneFocusNode,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: textTheme.titleMedium?.copyWith(
                color: const Color(0xFF111318),
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
              decoration: InputDecoration(
                hintText: 'Phone number',
                prefixText: '+60  ',
                filled: true,
                fillColor: const Color(0xFFF4F6FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFF0B72FF),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
              ),
            ),
            const SizedBox(height: 22),
            _MorphingSubmitButton(
              animation: _buttonController,
              label: 'Continue',
              onPressed: _continueToName,
            ),
          ] else
            _NameStep(
              animation: _nameStepController,
              phoneNumber: '+60 ${_phoneController.text}',
              nameController: _nameController,
              nameFocusNode: _nameFocusNode,
              onEditPhone: _editPhone,
              submitAnimation: _nameButtonController,
              onSubmit: _submitName,
            ),
        ],
      ),
    );
  }
}

class _NameStep extends StatelessWidget {
  const _NameStep({
    required this.animation,
    required this.phoneNumber,
    required this.nameController,
    required this.nameFocusNode,
    required this.onEditPhone,
    required this.submitAnimation,
    required this.onSubmit,
  });

  final Animation<double> animation;
  final String phoneNumber;
  final TextEditingController nameController;
  final FocusNode nameFocusNode;
  final VoidCallback onEditPhone;
  final Animation<double> submitAnimation;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SlowReveal(
          animation: animation,
          interval: const Interval(0, 0.36),
          child: _PhoneSummary(
            phoneNumber: phoneNumber,
            onEditPhone: onEditPhone,
          ),
        ),
        const SizedBox(height: 26),
        _SlowReveal(
          animation: animation,
          interval: const Interval(0.22, 0.58),
          child: Text(
            'Enter your name',
            textAlign: TextAlign.start,
            style: textTheme.bodyMedium?.copyWith(
              color: const Color.fromARGB(255, 84, 85, 89),
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(height: 10),
        _SlowReveal(
          animation: animation,
          interval: const Interval(0.42, 0.88),
          child: TextField(
            controller: nameController,
            focusNode: nameFocusNode,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            style: textTheme.titleMedium?.copyWith(
              color: const Color(0xFF111318),
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
            decoration: InputDecoration(
              hintText: 'Name',
              filled: true,
              fillColor: const Color(0xFFF4F6FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF0B72FF),
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _MorphingSubmitButton(
          animation: submitAnimation,
          label: 'Submit',
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _CreatingAccountIndicator extends StatelessWidget {
  const _CreatingAccountIndicator({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final isReady = animation.value >= 0.72;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeOutCubic,
              child: Row(
                key: ValueKey(isReady),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      isReady
                          ? 'Success, Your account is ready'
                          : 'Creating your account',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF111318).withValues(alpha: 0.68),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (isReady)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF12B76A),
                      size: 16,
                    )
                  else
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF0B72FF),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PhoneSummary extends StatelessWidget {
  const _PhoneSummary({required this.phoneNumber, required this.onEditPhone});

  final String phoneNumber;
  final VoidCallback onEditPhone;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4F6FA),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onEditPhone,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  phoneNumber,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF111318),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
              const Icon(
                Icons.edit_rounded,
                color: Color(0xFF0B72FF),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlowReveal extends StatelessWidget {
  const _SlowReveal({
    required this.animation,
    required this.interval,
    required this.child,
  });

  final Animation<double> animation;
  final Interval interval;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fadeAnimation = CurvedAnimation(
      parent: animation,
      curve: Interval(interval.begin, interval.end, curve: Curves.easeOut),
    );
    final slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: Interval(
              interval.begin,
              interval.end,
              curve: Curves.easeOutCubic,
            ),
          ),
        );

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(position: slideAnimation, child: child),
    );
  }
}

class _MorphingSubmitButton extends StatelessWidget {
  const _MorphingSubmitButton({
    required this.animation,
    required this.label,
    required this.onPressed,
  });

  final Animation<double> animation;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final morphAnimation = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, 0.74, curve: Curves.easeOutCubic),
    );
    final textAnimation = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.58, 1, curve: Curves.easeOut),
    );

    return SizedBox(
      height: 56,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              if (animation.value == 0) {
                return const SizedBox.shrink();
              }

              final width = lerpDouble(
                56,
                constraints.maxWidth,
                morphAnimation.value,
              )!;

              return Align(
                alignment: Alignment.center,
                child: Material(
                  color: const Color(0xFF0B72FF),
                  borderRadius: BorderRadius.circular(28),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: animation.isCompleted ? onPressed : null,
                    child: SizedBox(
                      width: width,
                      height: 56,
                      child: Center(
                        child: FadeTransition(
                          opacity: textAnimation,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
