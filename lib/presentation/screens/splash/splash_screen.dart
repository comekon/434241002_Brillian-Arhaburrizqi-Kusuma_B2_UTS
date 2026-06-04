import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _pulseController;
  late AnimationController _particleController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _textSlideUp;
  late Animation<double> _textFade;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );
    _textSlideUp = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _logoController.forward().then((_) {
      _textController.forward();
    });

    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    await authProvider.checkAuth();

    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient — dark mode: dark lime to dark charcoal
          Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF2A2F10),  // dark lime
                        Color(0xFF1C1C1C),  // dark charcoal
                        Color(0xFF131313),  // deep charcoal
                      ],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFBDFF00),
                        Color(0xFFA8E600),
                        Color(0xFF8ACC00),
                      ],
                    ),
            ),
          ),
          ...List.generate(8, (index) => _FloatingParticle(
            controller: _particleController,
            index: index,
          )),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            return Transform.scale(
                              scale: _pulseAnimation.value,
                              child: Container(
                                width: 130,
                                height: 130,
                                // Logo container — dark mode: white bg, black border, subtle shadow
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(32),
                                  border: Border.all(
                                    color: AppTheme.black,
                                    width: 2,
                                  ),
                                  boxShadow: isDark
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.4),
                                            blurRadius: 8,
                                            offset: const Offset(2, 4),
                                          ),
                                        ]
                                      : const [
                                          BoxShadow(
                                            color: AppTheme.black,
                                            blurRadius: 0,
                                            offset: Offset(4, 4),
                                          ),
                                        ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    const Icon(
                                      Icons.confirmation_num_outlined,
                                      size: 70,
                                      color: AppTheme.black,
                                    ),
                                    Positioned(
                                      right: 18,
                                      bottom: 22,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: isDark ? AppTheme.dkMintGreen : AppTheme.lime,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: AppTheme.black,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.notifications_active,
                                          size: 16,
                                          color: AppTheme.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
                AnimatedBuilder(
                  animation: _textController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _textSlideUp.value),
                      child: Opacity(
                        opacity: _textFade.value,
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Text(
                        'E-Ticketing',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppTheme.black,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 60,
                        height: 3,
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.dkMintGreen : const Color(0xFFE8C800),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Helpdesk System',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF555555),
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 60),
                AnimatedBuilder(
                  animation: _textController,
                  builder: (context, _) => Opacity(
                    opacity: _textFade.value,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? AppTheme.dkMintGreen : AppTheme.black,
                        ),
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

class _FloatingParticle extends StatelessWidget {
  final Animation<double> controller;
  final int index;

  const _FloatingParticle({required this.controller, required this.index});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final colors = isDark
        ? const [
            Color(0xFF3D4A18),  // muted dark lime
            Color(0xFF4A2E28),  // muted dark coral
            Color(0xFF283640),  // muted dark sky
            Color(0xFF2A4038),  // muted dark mint
            Color(0xFF342E42),  // muted dark lavender
            Color(0xFF4A3828),  // muted dark peach
            Color(0xFF4A2838),  // muted dark rose
            Color(0xFF2E3A2C),  // muted dark sage
          ]
        : const [
            Color(0xFFBDFF00), // lime
            Color(0xFFFFC4B0), // coral
            Color(0xFFC5DDFF), // sky
            Color(0xFFB8F0D8), // mint
            Color(0xFFDCC8FF), // lavender
            Color(0xFFFFE4CC), // peach
            Color(0xFFFFD6E0), // rose
            Color(0xFFD4E8D0), // sage
          ];

    final offsets = const [
      [Offset(-0.8, -0.6), Offset(0.9, 0.7)],
      [Offset(0.7, -0.8), Offset(-0.6, 0.9)],
      [Offset(-0.5, 0.7), Offset(0.8, -0.6)],
      [Offset(0.9, 0.5), Offset(-0.7, -0.8)],
      [Offset(-0.3, -0.9), Offset(0.5, 0.6)],
      [Offset(0.6, 0.9), Offset(-0.9, -0.4)],
      [Offset(-0.7, 0.3), Offset(0.4, -0.8)],
      [Offset(0.3, 0.8), Offset(-0.6, -0.5)],
    ];

    final sizes = [8.0, 6.0, 10.0, 5.0, 7.0, 9.0, 6.0, 8.0];
    final start = index * 0.12;

    final tween = Tween<Alignment>(
      begin: Alignment(offsets[index][0].dx, offsets[index][0].dy),
      end: Alignment(offsets[index][1].dx, offsets[index][1].dy),
    );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = ((controller.value - start) % 1.0).clamp(0.0, 1.0);
        final pos = tween.transform(t);
        final opacity = t < 0.5 ? t * 2 : (1 - t) * 2;

        return Align(
          alignment: pos,
          child: Opacity(
            opacity: opacity * (isDark ? 0.12 : 0.2),
            child: Container(
              width: sizes[index],
              height: sizes[index],
              decoration: BoxDecoration(
                color: colors[index],
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
