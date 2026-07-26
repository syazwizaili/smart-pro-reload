import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _orbTravel;
  late final Animation<double> _labelFade;
  late final Animation<Offset> _labelSlide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _orbTravel = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.72, curve: Curves.easeOutCubic),
    );
    _labelFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.74, 1, curve: Curves.easeOut),
    );
    _labelSlide = Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.74, 1, curve: Curves.easeOutCubic),
          ),
        );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const _WelcomeBackdrop(),
          _AnimatedBlueOrb(animation: _orbTravel),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 18,
                  left: 28,
                  child: FadeTransition(
                    opacity: _labelFade,
                    child: SlideTransition(
                      position: _labelSlide,
                      child: const _BrandLabel(),
                    ),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 48, 28, 32),
                      child: _WelcomeContent(
                        animation: _controller,
                        onGetStarted: () => context.go('/phone-number'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandLabel extends StatelessWidget {
  const _BrandLabel();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Smart Pro',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: const Color(0xFF111318),
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
    );
  }
}

class _WelcomeBackdrop extends StatelessWidget {
  const _WelcomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(color: Colors.white),
      child: SizedBox.expand(),
    );
  }
}

class _AnimatedBlueOrb extends StatelessWidget {
  const _AnimatedBlueOrb({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final orbSize = width > height ? width * 1.35 : height * 0.92;
            final startTop = -orbSize * 0.78;
            final endTop = height - orbSize * 0.62;

            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final top = startTop + ((endTop - startTop) * animation.value);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: top,
                      left: (width - orbSize) / 2,
                      width: orbSize,
                      height: orbSize,
                      child: child!,
                    ),
                  ],
                );
              },
              child: const _BlueOrb(),
            );
          },
        ),
      ),
    );
  }
}

class _BlueOrb extends StatelessWidget {
  const _BlueOrb();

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
                center: const Alignment(0, -0.1),
                radius: 0.72,
                colors: [
                  const Color.fromARGB(
                    255,
                    24,
                    50,
                    244,
                  ).withValues(alpha: 0.98),
                  const Color.fromARGB(255, 5, 56, 241).withValues(alpha: 0.96),
                  const Color(0xFF078BFF).withValues(alpha: 0.92),
                  const Color.fromARGB(
                    255,
                    62,
                    175,
                    255,
                  ).withValues(alpha: 0.8),
                  const Color.fromARGB(255, 68, 186, 255).withValues(alpha: 0),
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
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent({required this.animation, required this.onGetStarted});

  final Animation<double> animation;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox.shrink(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StaggeredReveal(
                      animation: animation,
                      interval: const Interval(0.48, 0.6),
                      child: const _AppMark(),
                    ),
                    const SizedBox(height: 24),
                    _StaggeredReveal(
                      animation: animation,
                      interval: const Interval(0.54, 0.66),
                      child: Text(
                        'Your laundry\nwallet, upgraded',
                        style: textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontSize: 32,
                          height: 1.04,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _StaggeredReveal(
                      animation: animation,
                      interval: const Interval(0.62, 0.72),
                      child: Text(
                        'Check balances, reload funds, manage RFID cards, and review laundry usage from one fast app.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.62),
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _MorphingGetStartedButton(
                      animation: animation,
                      interval: const Interval(0.76, 1),
                      onPressed: onGetStarted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StaggeredReveal extends StatelessWidget {
  const _StaggeredReveal({
    required this.animation,
    required this.interval,
    required this.child,
  });

  final Animation<double> animation;
  final Interval interval;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curvedAnimation = CurvedAnimation(parent: animation, curve: interval);
    final offsetAnimation =
        Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero).animate(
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
      opacity: curvedAnimation,
      child: SlideTransition(position: offsetAnimation, child: child),
    );
  }
}

class _MorphingGetStartedButton extends StatelessWidget {
  const _MorphingGetStartedButton({
    required this.animation,
    required this.interval,
    required this.onPressed,
  });

  final Animation<double> animation;
  final Interval interval;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final morphAnimation = CurvedAnimation(
      parent: animation,
      curve: Interval(
        interval.begin,
        interval.begin + ((interval.end - interval.begin) * 0.72),
        curve: Curves.easeOutCubic,
      ),
    );
    final textAnimation = CurvedAnimation(
      parent: animation,
      curve: Interval(
        interval.begin + ((interval.end - interval.begin) * 0.62),
        interval.end,
        curve: Curves.easeOut,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final width = lerpDouble(
              56,
              constraints.maxWidth,
              morphAnimation.value,
            )!;

            return Align(
              alignment: Alignment.center,
              child: Semantics(
                button: true,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPressed,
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
              ),
            );
          },
          child: Text(
            'Get started',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF111318),
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
        );
      },
    );
  }
}

class _AppMark extends StatelessWidget {
  const _AppMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Icon(
        Icons.water_drop_rounded,
        size: 24,
        color: Color(0xFF111318),
      ),
    );
  }
}
