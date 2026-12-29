import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/qibla_math.dart';
import '../../../data/services/qibla_compass_service.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة محدد القبلة — مطابقة لتشريح التقرير 5.6 و5.7 (صفحة 13 و14):
/// - زاوية القبلة المحسوبة بالمعادلة الكروية الدقيقة (ص20).
/// - خريطة بخط متقطع يصل موقعك بالكعبة (تعمل دون إنترنت).
/// - 5 أشكال قابلة للاختيار للبوصلة.
/// - رسالة «أنت الآن تواجه مكة» مع اهتزاز عند المحاذاة ±3°.
/// - إرشاد «أدر يميناً/يساراً X°» + تنبيه معايرة حركة الرقم 8.
/// - وضع بديل عند غياب حساس البوصلة (ص17) وتخطيط جانبي للأجهزة اللوحية (ص14).
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  final QiblaCompassService _compassService = const QiblaCompassService();
  StreamSubscription<CompassEvent>? _sub;
  double? _heading;
  bool _sensorMissing = false;
  bool _wasAligned = false;
  int _dialStyle = 0; // 0..4 (خمسة أشكال للبوصلة)

  @override
  void initState() {
    super.initState();
    final stream = _compassService.headingStream;
    if (stream == null) {
      _sensorMissing = true;
    } else {
      _sub = stream.listen(
        (event) {
          if (!mounted) return;
          if (event.heading == null) {
            setState(() => _sensorMissing = true);
            return;
          }
          setState(() {
            _sensorMissing = false;
            _heading = event.heading;
          });
          _checkAlignmentHaptic();
        },
        onError: (_) {
          if (mounted) setState(() => _sensorMissing = true);
        },
      );
    }
  }

  double get _qiblaBearing => QiblaMath.calculateBearingDegrees(
        widget.controller.settings.latitude,
        widget.controller.settings.longitude,
      );

  double get _distanceKm => QiblaMath.distanceToKaabaKm(
        widget.controller.settings.latitude,
        widget.controller.settings.longitude,
      );

  void _checkAlignmentHaptic() {
    if (_heading == null) return;
    final turn = QiblaMath.relativeTurnDegrees(
      qiblaBearing: _qiblaBearing,
      deviceHeading: _heading!,
    );
    final aligned = turn.abs() <= 3.0;
    if (aligned && !_wasAligned) {
      HapticFeedback.heavyImpact();
    }
    _wasAligned = aligned;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final bearing = _qiblaBearing;
    final bearingInt = bearing.round();
    final heading = _heading;
    final turn = heading != null
        ? QiblaMath.relativeTurnDegrees(
            qiblaBearing: bearing,
            deviceHeading: heading,
          )
        : null;
    final isAligned = turn != null && turn.abs() <= 3.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.qibla}: $bearingInt°'),
        actions: [
          IconButton(
            tooltip: 'المعايرة',
            icon: const Icon(Icons.screen_rotation_alt),
            onPressed: () => _showCalibrationDialog(context, s),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final mapCard = _buildOfflineMapCard(context, bearing);
          final compassCard = _buildCompassArea(context, s, bearing, heading, turn, isAligned);

          if (isWide) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(child: mapCard),
                  const SizedBox(width: 16),
                  Expanded(child: compassCard),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              mapCard,
              const SizedBox(height: 16),
              compassCard,
              const SizedBox(height: 16),
              _buildDialPicker(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOfflineMapCard(BuildContext context, double bearing) {
    final theme = Theme.of(context);
    final settings = widget.controller.settings;
    return SakinaCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(
              painter: _QiblaPathMapPainter(
                userLat: settings.latitude,
                userLon: settings.longitude,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(settings.cityName, style: theme.textTheme.labelLarge),
              Text(
                '${_distanceKm.round()} كم إلى مكة المكرمة',
                style: const TextStyle(
                  color: AppColors.mintAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompassArea(
    BuildContext context,
    AppStrings s,
    double bearing,
    double? heading,
    double? turn,
    bool isAligned,
  ) {
    final theme = Theme.of(context);
    final needleAngleRad = heading != null
        ? ((bearing - heading) * math.pi / 180.0)
        : (bearing * math.pi / 180.0);

    String statusText;
    if (_sensorMissing || heading == null) {
      statusText = s.noCompassSensor;
    } else if (isAligned) {
      statusText = s.facingMakkah;
    } else if (turn! > 0) {
      statusText = '${s.turnRight} ${turn.abs().round()}°';
    } else {
      statusText = '${s.turnLeft} ${turn.abs().round()}°';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: isAligned
                ? [
                    BoxShadow(
                      color: AppColors.actionGreen.withOpacity(0.55),
                      blurRadius: 34,
                      spreadRadius: 6,
                    ),
                  ]
                : const [],
          ),
          child: CustomPaint(
            painter: _CompassDialPainter(
              styleIndex: _dialStyle,
              dialRotationRad: heading != null ? (-heading * math.pi / 180.0) : 0,
              needleAngleRad: needleAngleRad,
              isAligned: isAligned,
            ),
          ),
        ),
        const SizedBox(height: 18),
        SakinaCard(
          backgroundColor: isAligned
              ? AppColors.actionGreen.withOpacity(0.22)
              : null,
          borderColor: isAligned ? AppColors.mintAccent : null,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isAligned
                    ? Icons.check_circle
                    : (_sensorMissing ? Icons.info_outline : Icons.navigation),
                color: isAligned ? AppColors.mintAccent : AppColors.gold,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  statusText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isAligned ? AppColors.mintAccent : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDialPicker() {
    const labels = ['زمردي', 'كلاسيكي', 'ذهبي', 'بحري', 'مضغوط'];
    const colors = [
      AppColors.actionGreen,
      AppColors.primaryGreen,
      AppColors.gold,
      Color(0xFF38BDF8),
      Color(0xFFE11D48),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('أشكال البوصلة (5 تصاميم)'),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (i) {
            final selected = _dialStyle == i;
            return InkWell(
              onTap: () => setState(() => _dialStyle = i),
              borderRadius: BorderRadius.circular(30),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors[i].withOpacity(0.2),
                      border: Border.all(
                        color: selected ? Colors.white : colors[i],
                        width: selected ? 2.5 : 1.2,
                      ),
                    ),
                    child: Icon(Icons.explore, color: colors[i]),
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i], style: const TextStyle(fontSize: 11)),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  void _showCalibrationDialog(BuildContext context, AppStrings s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('معايرة البوصلة'),
        content: Text(
          '${s.calibrateHint}\n\nقد يؤثر المغناطيس أو أغطية الهاتف المعدنية على دقة القراءة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  _CompassDialPainter({
    required this.styleIndex,
    required this.dialRotationRad,
    required this.needleAngleRad,
    required this.isAligned,
  });

  final int styleIndex;
  final double dialRotationRad;
  final double needleAngleRad;
  final bool isAligned;

  Color get _accent {
    switch (styleIndex) {
      case 1:
        return AppColors.primaryGreen;
      case 2:
        return AppColors.gold;
      case 3:
        return const Color(0xFF38BDF8);
      case 4:
        return const Color(0xFFE11D48);
      default:
        return AppColors.actionGreen;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 8;

    // قرص البوصلة
    final bgPaint = Paint()
      ..color = styleIndex == 2 ? const Color(0xFF2B2412) : AppColors.darkCard;
    canvas.drawCircle(center, radius, bgPaint);

    final borderPaint = Paint()
      ..color = isAligned ? AppColors.mintAccent : _accent.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, borderPaint);

    // التدريجات والاتجاهات مع دوران الجهاز
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(dialRotationRad);

    for (var i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180.0;
      final isMajor = i % 9 == 0;
      final inner = radius - (isMajor ? 16 : 9);
      final p1 = Offset(math.sin(angle) * inner, -math.cos(angle) * inner);
      final p2 = Offset(math.sin(angle) * (radius - 2), -math.cos(angle) * (radius - 2));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isMajor ? Colors.white70 : Colors.white24
          ..strokeWidth = isMajor ? 2 : 1,
      );
    }

    const dirs = ['N', 'E', 'S', 'W'];
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final pos = Offset(
        math.sin(angle) * (radius - 32),
        -math.cos(angle) * (radius - 32),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: dirs[i],
          style: TextStyle(
            color: i == 0 ? AppColors.mintAccent : Colors.white70,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
    canvas.restore();

    // إبرة القبلة الخضراء المتوهجة
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(needleAngleRad);

    final topNeedle = Path()
      ..moveTo(0, -radius + 26)
      ..lineTo(14, 0)
      ..lineTo(-14, 0)
      ..close();
    canvas.drawPath(
      topNeedle,
      Paint()..color = isAligned ? AppColors.mintAccent : _accent,
    );

    final bottomNeedle = Path()
      ..moveTo(0, radius - 48)
      ..lineTo(10, 0)
      ..lineTo(-10, 0)
      ..close();
    canvas.drawPath(bottomNeedle, Paint()..color = Colors.white24);

    // رمز الكعبة عند طرف الإبرة
    canvas.drawRect(
      Rect.fromCenter(center: Offset(0, -radius + 20), width: 16, height: 16),
      Paint()..color = Colors.black,
    );
    canvas.drawRect(
      Rect.fromLTWH(-8, -radius + 16, 16, 3),
      Paint()..color = AppColors.gold,
    );
    canvas.restore();

    canvas.drawCircle(center, 8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) =>
      oldDelegate.dialRotationRad != dialRotationRad ||
      oldDelegate.needleAngleRad != needleAngleRad ||
      oldDelegate.isAligned != isAligned ||
      oldDelegate.styleIndex != styleIndex;
}

/// خريطة مبسّطة تعمل 100% دون إنترنت بخط متقطع يصل موقعك بالكعبة المشرفة.
class _QiblaPathMapPainter extends CustomPainter {
  _QiblaPathMapPainter({required this.userLat, required this.userLon});

  final double userLat;
  final double userLon;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0A4342);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      bg,
    );

    // خطوط شبكة جغرافية خفيفة
    final gridPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    Offset project(double lat, double lon) {
      final x = ((lon + 20) / 85.0).clamp(0.1, 0.9) * size.width;
      final y = (1 - ((lat + 5) / 65.0).clamp(0.12, 0.88)) * size.height;
      return Offset(x, y);
    }

    final pUser = project(userLat, userLon);
    final pKaaba = project(21.4225, 39.8262);

    // خط متقطع يصل الموقع بالكعبة
    const segments = 24;
    final linePaint = Paint()
      ..color = AppColors.mintAccent
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < segments; i += 2) {
      final t1 = i / segments;
      final t2 = (i + 1) / segments;
      canvas.drawLine(
        Offset.lerp(pUser, pKaaba, t1)!,
        Offset.lerp(pUser, pKaaba, t2)!,
        linePaint,
      );
    }

    // نقطة المستخدم
    canvas.drawCircle(pUser, 7, Paint()..color = AppColors.mintAccent);
    canvas.drawCircle(pUser, 12, Paint()..color = AppColors.mintAccent.withOpacity(0.25));

    // نقطة الكعبة
    canvas.drawRect(
      Rect.fromCenter(center: pKaaba, width: 16, height: 16),
      Paint()..color = Colors.black,
    );
    canvas.drawRect(
      Rect.fromLTWH(pKaaba.dx - 8, pKaaba.dy - 4, 16, 3),
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant _QiblaPathMapPainter oldDelegate) =>
      oldDelegate.userLat != userLat || oldDelegate.userLon != userLon;
}
