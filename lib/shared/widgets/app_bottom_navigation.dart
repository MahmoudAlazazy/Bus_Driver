import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class AppBottomNavigation extends StatefulWidget {
  const AppBottomNavigation({super.key, required this.currentIndex});
  final int currentIndex;

  static const _routes = ['/home', '/past-rides', '/chat', '/profile'];

  // (أيقونة عادية، أيقونة مفعّلة، اللابل)
  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
    (Icons.history_outlined, Icons.history_rounded, 'الرحلات'),
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'الشات'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'حسابي'),
  ];

  @override
  State<AppBottomNavigation> createState() => _AppBottomNavigationState();
}

class _AppBottomNavigationState extends State<AppBottomNavigation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lightController;

  @override
  void initState() {
    super.initState();
    _lightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _lightController.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == widget.currentIndex) return;
    Navigator.pushReplacementNamed(context, AppBottomNavigation._routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const accent = AppColors.primary;
    final count = AppBottomNavigation._items.length;
    final target = widget.currentIndex.clamp(0, count - 1).toDouble();
    // في RTL الـ Row بيرتب العناصر من اليمين، فلازم نعكس مكان القبة.
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return ColoredBox(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 82,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (context, position, _) {
                return AnimatedBuilder(
                  animation: _lightController,
                  builder: (context, _) {
                    return RepaintBoundary(
                      child: CustomPaint(
                        painter: _LedNavPainter(
                          dark: dark,
                          accent: accent,
                          lightProgress: _lightController.value,
                          activePosition:
                              rtl ? (count - 1) - position : position,
                          itemCount: count,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: List.generate(count, (index) {
                            final item = AppBottomNavigation._items[index];
                            final selected = widget.currentIndex == index;
                            return Expanded(
                              child: Semantics(
                                button: true,
                                selected: selected,
                                label: item.$3,
                                child: _NavItem(
                                  icon: selected ? item.$2 : item.$1,
                                  label: item.$3,
                                  selected: selected,
                                  dark: dark,
                                  accent: accent,
                                  onTap: () => _select(index),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.dark,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool dark;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inactive = dark ? Colors.white70 : AppColors.mutedText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(32),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, selected ? -3 : 2, 0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                icon,
                key: ValueKey('$label-$selected'),
                color: selected ? accent : inactive,
                size: 24,
                shadows: selected
                    ? [
                        Shadow(
                          color: accent.withValues(alpha: .65),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(height: 3),
            // نقطة LED صغيرة تحت الأيقونة للعنصر المحدد بس.
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: selected ? 5 : 0,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent,
                boxShadow: selected
                    ? [BoxShadow(color: accent, blurRadius: 7)]
                    : null,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: selected ? 11 : 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected
                    ? (dark ? Colors.white : AppColors.text)
                    : inactive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LedNavPainter extends CustomPainter {
  const _LedNavPainter({
    required this.dark,
    required this.accent,
    required this.lightProgress,
    required this.activePosition,
    required this.itemCount,
  });

  final bool dark;
  final Color accent;
  final double lightProgress;

  /// رقم العنصر النشط (كسري عشان الأنيميشن).
  final double activePosition;
  final int itemCount;

  Shader _fadeShader(Size size, double alpha) {
    return LinearGradient(
      colors: [
        accent.withValues(alpha: 0),
        accent.withValues(alpha: alpha),
        accent.withValues(alpha: alpha),
        accent.withValues(alpha: 0),
      ],
      stops: const [0, .10, .90, 1],
    ).createShader(Offset.zero & size);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(h / 2),
    );

    // ظل ناعم تحت الكبسولة.
    canvas.drawShadow(
      Path()..addRRect(rrect),
      dark ? Colors.black : Colors.black.withValues(alpha: .45),
      10,
      true,
    );

    // جسم الكبسولة.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff24272C), Color(0xff0B0C0E)]
              : [AppColors.surface, AppColors.background],
        ).createShader(Offset.zero & size),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    // مسار الـ LED: خط مستقيم تحت، وقبة دايرية فوق العنصر النشط متوصلة
    // بالخط بقوسين صغيرين (fillet) من غير زوايا حادة.
    const peak = 7.0; // y قمة القبة
    const R = 30.0; // نصف قطر القبة
    const f = 10.0; // نصف قطر الـ fillet
    final by = h - 3.0; // y الخط السفلي
    final cx = ((activePosition + .5) * w / itemCount)
        .clamp(R + 6, w - R - 6)
        .toDouble();

    final ccy = peak + R;
    final fcy = by - f;
    final dy = ccy - fcy;
    final dx = math.sqrt((R + f) * (R + f) - dy * dy);
    final t = R / (R + f);
    final pL = Offset(cx - dx * t, ccy + (fcy - ccy) * t);
    final pR = Offset(cx + dx * t, pL.dy);

    Path dome(Path p) => p
      ..lineTo(cx - dx, by)
      ..arcToPoint(pL, radius: const Radius.circular(f), clockwise: false)
      ..arcToPoint(
        pR,
        radius: const Radius.circular(R),
        clockwise: true,
        largeArc: true,
      )
      ..arcToPoint(
        Offset(cx + dx, by),
        radius: const Radius.circular(f),
        clockwise: false,
      );

    final path = dome(Path()..moveTo(0, by))..lineTo(w, by);

    // توهج خفيف جوه القبة.
    final humpArea = dome(Path()..moveTo(cx - dx, by))..close();
    canvas.drawPath(
      humpArea,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: .20),
            accent.withValues(alpha: .04),
          ],
        ).createShader(Rect.fromLTWH(cx - R, peak, R * 2, by - peak)),
    );

    // توهج عريض ناعم.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = _fadeShader(size, .40)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // توهج أضيق.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = _fadeShader(size, .65)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // خط الـ LED الحاد.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = _fadeShader(size, .95),
    );

    // نبضة ضوء بتمشي على الخط.
    final metrics = path.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final metric = metrics.first;
      final segmentLength = metric.length * .12;
      final start = metric.length * lightProgress;
      final end = start + segmentLength;
      final movingPath = Path();

      if (end <= metric.length) {
        movingPath.addPath(metric.extractPath(start, end), Offset.zero);
      } else {
        movingPath.addPath(
          metric.extractPath(start, metric.length),
          Offset.zero,
        );
        movingPath.addPath(
          metric.extractPath(0, end - metric.length),
          Offset.zero,
        );
      }

      final pulseColor = dark
          ? Colors.white
          : Color.lerp(accent, Colors.black, .35)!;
      final pulse = .5 + (.3 * math.sin(lightProgress * math.pi * 2));
      canvas.drawPath(
        movingPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..color = pulseColor.withValues(
            alpha: pulse.clamp(.15, .85).toDouble(),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        movingPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round
          ..color = pulseColor.withValues(alpha: .7),
      );
    }

    canvas.restore();

    // حد رفيع حوالين الكبسولة.
    canvas.drawRRect(
      rrect.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = (dark ? Colors.white : Colors.black).withValues(alpha: .10),
    );
  }

  @override
  bool shouldRepaint(covariant _LedNavPainter oldDelegate) {
    return oldDelegate.dark != dark ||
        oldDelegate.accent != accent ||
        oldDelegate.lightProgress != lightProgress ||
        oldDelegate.activePosition != activePosition ||
        oldDelegate.itemCount != itemCount;
  }
}