import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/utils/app_navigator.dart';
import '../../analytics/presentation/analytics_provider.dart';
import '../../dashboard/presentation/dashboard_screen.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> with TickerProviderStateMixin {
  late final AnimationController _masterController;
  late final AnimationController _shimmerController;
  late final AnimationController _particleController;
  late final AnimationController _pulseController;

  late final Animation<double> _overlayFade;
  late final Animation<double> _dividerScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoTranslateY;
  late final Animation<double> _subtitleFade;
  late final Animation<double> _subtitleTranslateY;
  late final Animation<double> _taglineFade;
  late final Animation<double> _progressFade;
  late final Animation<double> _exitFade;

  late final Animation<double> _shimmerAnim;

  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _overlayFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.00, 0.20, curve: Curves.easeIn),
      ),
    );

    _dividerScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.10, 0.40, curve: Curves.easeOutCubic),
      ),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.20, 0.55, curve: Curves.easeOut),
      ),
    );
    _logoTranslateY = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.20, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.38, 0.65, curve: Curves.easeOut),
      ),
    );
    _subtitleTranslateY = Tween<double>(begin: 16.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.38, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFade = Tween<double>(begin: 0.0, end: 0.7).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.52, 0.75, curve: Curves.easeOut),
      ),
    );

    _progressFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.65, 0.85, curve: Curves.easeOut),
      ),
    );

    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.88, 1.00, curve: Curves.easeIn),
      ),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _masterController.forward();
    _loadAndNavigate();
  }

  Future<void> _loadAndNavigate() async {
    final startTime = DateTime.now();

    try {
      await ref.read(appConfigProvider.future);
      await ref.read(analyticsProvider.future);

      final elapsed = DateTime.now().difference(startTime);
      if (elapsed.inMilliseconds < 3200) {
        await Future.delayed(Duration(milliseconds: 3200 - elapsed.inMilliseconds));
      }

      await HapticFeedback.lightImpact();
      if (mounted) {
        AppNavigator.pushAndClearStack(context, const DashboardScreen(), transition: AppTransition.scaleFade);
      }
    } catch (e) {
      debugPrint("Initialization Error: $e");
    }
  }

  @override
  void dispose() {
    _masterController.dispose();
    _shimmerController.dispose();
    _particleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.burgundyDark,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _masterController,
          _shimmerController,
          _particleController,
          _pulseController,
        ]),
        builder: (context, _) {
          return FadeTransition(
            opacity: _exitFade,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBackground(),

                _buildParticles(size),

                _buildVignette(),

                _buildContent(size),

                _buildCornerOrnaments(size),
              ],
            ),
          );
        },
      ),
    );
  }


  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.0, -0.2),
          radius: 1.4,
          colors: [
            AppColors.burgundyMid,
            AppColors.burgundyDark,
            const Color(0xFF1A0508),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }


  Widget _buildParticles(Size size) {
    return Opacity(
      opacity: _overlayFade.value * 0.55,
      child: CustomPaint(
        size: size,
        painter: _ParticlePainter(
          rotation: _particleController.value * 2 * math.pi,
          goldColor: AppColors.goldAccent,
        ),
      ),
    );
  }


  Widget _buildVignette() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.45),
          ],
          stops: const [0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildContent(Size size) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildEmblem(),

          const SizedBox(height: 36),

          _buildGoldDivider(),

          const SizedBox(height: 28),

          FadeTransition(
            opacity: _logoFade,
            child: Transform.translate(
              offset: Offset(0, _logoTranslateY.value),
              child: const Text(
                'كيستون',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Ruqaa',
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldAccent,
                  letterSpacing: 3.0,
                  shadows: [
                    Shadow(
                      color: Color(0x88D4AF37),
                      blurRadius: 28,
                      offset: Offset(0, 4),
                    ),
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          FadeTransition(
            opacity: _subtitleFade,
            child: Transform.translate(
              offset: Offset(0, _subtitleTranslateY.value),
              child: Text(
                'keystone',
                style: TextStyle(
                  fontFamily: 'Almarai',
                  fontSize: 15,
                  fontWeight: FontWeight.w300,
                  color: AppColors.goldAccent.withValues(alpha: 0.75),
                  letterSpacing: 8.0,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildGoldDivider(),

          const SizedBox(height: 28),

          FadeTransition(
            opacity: _taglineFade,
            child: Text(
              'نظام إدارة بطاقات الأفراح',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.goldAccent.withValues(alpha: 0.6),
                letterSpacing: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 60),

          FadeTransition(
            opacity: _progressFade,
            child: _buildProgressIndicator(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmblem() {
    return FadeTransition(
      opacity: _logoFade,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer pulse ring
          Transform.scale(
            scale: _pulseAnim.value,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.goldAccent.withValues(alpha: 0.12),
                  width: 1.0,
                ),
              ),
            ),
          ),

          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.25),
                width: 1.0,
              ),
            ),
          ),

          ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) {
              return LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.0),
                  AppColors.goldAccent.withValues(alpha: 0.9),
                  AppColors.goldAccent.withValues(alpha: 0.0),
                ],
                stops: [
                  (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                  _shimmerAnim.value.clamp(0.0, 1.0),
                  (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                ],
              ).createShader(rect);
            },
            child: Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.burgundyMid.withValues(alpha: 0.8),
                    AppColors.burgundyDark,
                  ],
                ),
                border: Border.all(
                  color: AppColors.goldAccent.withValues(alpha: 0.5),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldAccent.withValues(alpha: 0.12),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              // Monogram / icon inside
              child: Center(
                child: Text(
                  '✦',
                  style: TextStyle(
                    fontSize: 36,
                    color: AppColors.goldAccent.withValues(alpha: 0.85),
                    shadows: [
                      Shadow(
                        color: AppColors.goldAccent.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoldDivider() {
    return ScaleTransition(
      scale: _dividerScale,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _thinLine(80),
          const SizedBox(width: 8),
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 6,
              height: 6,
              color: AppColors.goldAccent.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(width: 8),
          _thinLine(80),
        ],
      ),
    );
  }

  Widget _thinLine(double width) {
    return Container(
      width: width,
      height: 0.8,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.goldAccent.withValues(alpha: 0.75),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 1.2,
            color: AppColors.goldAccent.withValues(alpha: 0.65),
            backgroundColor: AppColors.goldAccent.withValues(alpha: 0.1),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'جاري التحميل…',
          style: TextStyle(
            fontFamily: 'Almarai',
            fontSize: 11,
            letterSpacing: 1.2,
            color: AppColors.goldAccent.withValues(alpha: 0.4),
          ),
        ),
      ],
    );
  }

  Widget _buildCornerOrnaments(Size size) {
    return FadeTransition(
      opacity: _overlayFade,
      child: CustomPaint(
        size: size,
        painter: _CornerOrnamentPainter(
          color: AppColors.goldAccent.withValues(alpha: 0.18),
        ),
      ),
    );
  }
}


/// Draws subtle ambient star/diamond particles
class _ParticlePainter extends CustomPainter {
  final double rotation;
  final Color goldColor;

  const _ParticlePainter({required this.rotation, required this.goldColor});

  static const _particles = [
    (0.15, 0.12, 3.0, 0.30),
    (0.82, 0.08, 2.0, 0.20),
    (0.72, 0.22, 1.5, 0.25),
    (0.08, 0.35, 2.5, 0.18),
    (0.90, 0.42, 2.0, 0.22),
    (0.20, 0.75, 1.5, 0.20),
    (0.78, 0.78, 3.0, 0.28),
    (0.50, 0.88, 2.0, 0.15),
    (0.35, 0.18, 1.5, 0.20),
    (0.65, 0.60, 2.5, 0.18),
    (0.10, 0.60, 2.0, 0.15),
    (0.88, 0.65, 1.5, 0.22),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (dx, dy, sz, op) in _particles) {
      final paint = Paint()
        ..color = goldColor.withValues(alpha: op)
        ..style = PaintingStyle.fill;

      final cx = size.width * dx;
      final cy = size.height * dy;
      final orbit = sz * 6;
      final x = cx + math.cos(rotation + dx * 6) * orbit;
      final y = cy + math.sin(rotation + dy * 6) * orbit;

      final path = Path();
      path.moveTo(x, y - sz);
      path.lineTo(x + sz * 0.6, y);
      path.lineTo(x, y + sz);
      path.lineTo(x - sz * 0.6, y);
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.rotation != rotation;
}

class _CornerOrnamentPainter extends CustomPainter {
  final Color color;
  const _CornerOrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.square;

    const len = 28.0;
    const margin = 20.0;

    _drawBracket(canvas, paint, margin, margin, len, 1, 1);
    _drawBracket(canvas, paint, size.width - margin, margin, len, -1, 1);
    _drawBracket(canvas, paint, margin, size.height - margin, len, 1, -1);
    _drawBracket(
        canvas, paint, size.width - margin, size.height - margin, len, -1, -1);
  }

  void _drawBracket(Canvas canvas, Paint paint, double x, double y,
      double len, double sx, double sy) {
    canvas.drawLine(Offset(x, y), Offset(x + sx * len, y), paint);
    canvas.drawLine(Offset(x, y), Offset(x, y + sy * len), paint);
    canvas.drawCircle(Offset(x, y), 2.0, paint..style = PaintingStyle.fill);
    paint.style = PaintingStyle.stroke;
  }

  @override
  bool shouldRepaint(_CornerOrnamentPainter old) => false;
}