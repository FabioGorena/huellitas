import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A jointed, side-view mascot. Only the illustration repaints during a stride.
class Hound extends StatefulWidget {
  const Hound({super.key, this.running = false});
  final bool running;
  @override
  State<Hound> createState() => _HoundState();
}

class _HoundState extends State<Hound> with SingleTickerProviderStateMixin {
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );
  bool? reduced;

  void play() {
    motion.stop();
    if (reduced == true) {
      motion.value = 1;
    } else if (widget.running) {
      motion.repeat();
    } else {
      motion.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = MediaQuery.disableAnimationsOf(context);
    if (next != reduced) {
      reduced = next;
      play();
    }
  }

  @override
  void didUpdateWidget(Hound oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.running != widget.running) play();
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onTap: play,
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _HoundPainter(motion, widget.running),
        size: Size.infinite,
      ),
    ),
  );
}

class _HoundPainter extends CustomPainter {
  _HoundPainter(this.motion, this.running) : super(repaint: motion);
  final Animation<double> motion;
  final bool running;

  @override
  void paint(Canvas c, Size size) {
    const ink = Color(0xff33233e);
    const fur = Color(0xffed9763);
    const ears = Color(0xff8e4c46);
    const shadow = Color(0xffb86753);
    const white = Color(0xffffe9c7);
    const pink = Color(0xffed7196);
    const violet = Color(0xff7e59cb);
    final p = Paint()..isAntiAlias = true;
    void fill(Path path, Color color) => c.drawPath(path, p..color = color);
    void oval(double x, double y, double w, double h, Color color) =>
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          p..color = color,
        );
    void line(Path path, Color color, double width) {
      c.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final scale = math.min(size.width / 300, size.height / 184);
    c.save();
    c.translate(
      (size.width - 300 * scale) / 2,
      (size.height - 184 * scale) / 2,
    );
    c.scale(scale);
    final phase = motion.value * math.pi * 6;
    final strength = running ? 1.0 : (1 - motion.value);
    final stride = math.sin(phase) * strength;
    final lift = math.cos(phase) * strength;
    // An oval track, a low sun and short speed marks frame the silhouette.
    oval(149, 85, 151, 151, const Color(0xffe7d9ff));
    oval(147, 152, 175 - 10 * lift.abs(), 12, const Color(0xffb7a1d7));
    for (final point in [
      const Offset(37, 73),
      const Offset(65, 40),
      const Offset(246, 94),
    ]) {
      final x = point.dx - 4 * stride, y = point.dy;
      line(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + 13, y - 2),
        violet,
        2.5,
      );
    }
    c.translate(2 * stride, -4 * lift.abs());
    void leg(double x, double y, double angle, Color color) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      line(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(1, 13, -5, 23)
          ..lineTo(-1, 35)
          ..lineTo(7, 35),
        color,
        10,
      );
      c.restore();
    }

    leg(125, 106, .48 - .7 * stride, shadow);
    leg(174, 108, -.35 + .65 * stride, shadow);
    line(
      Path()
        ..moveTo(111, 98)
        ..quadraticBezierTo(78, 99, 70, 73 - 8 * stride)
        ..quadraticBezierTo(64, 65, 62, 73),
      fur,
      12,
    );
    fill(
      Path()
        ..moveTo(99, 99)
        ..cubicTo(99, 83, 117, 78, 137, 81)
        ..cubicTo(165, 86, 176, 82, 187, 69)
        ..lineTo(201, 82)
        ..cubicTo(197, 107, 176, 120, 146, 117)
        ..cubicTo(121, 117, 99, 118, 99, 99)
        ..close(),
      fur,
    );
    oval(121, 91, 25, 13, shadow);
    leg(114, 109, -.38 + .75 * stride, fur);
    leg(177, 106, .48 - .77 * stride, fur);
    c.save();
    c.translate(195, 72);
    c.rotate(-.08 + lift * .055);
    fill(
      Path()
        ..moveTo(-20, 6)
        ..cubicTo(-27, -26, -7, -43, 18, -33)
        ..quadraticBezierTo(30, -28, 31, -12)
        ..quadraticBezierTo(32, -5, 48, -7)
        ..quadraticBezierTo(57, -6, 49, 4)
        ..quadraticBezierTo(42, 15, 17, 14)
        ..quadraticBezierTo(5, 27, -14, 18)
        ..close(),
      fur,
    );
    fill(
      Path()
        ..moveTo(12, -6)
        ..quadraticBezierTo(23, 0, 47, -6)
        ..quadraticBezierTo(55, -5, 47, 5)
        ..quadraticBezierTo(30, 23, 11, 12)
        ..close(),
      white,
    );
    oval(48, -6, 11, 9, ink);
    oval(20, -17, 5.5, 7, ink);
    oval(21, -18.5, 1.8, 2, Colors.white);
    line(
      Path()
        ..moveTo(22, 10)
        ..quadraticBezierTo(29, 15, 37, 9),
      ink,
      2,
    );
    c.save();
    c.translate(30, 12);
    c.rotate(-.3 + .15 * stride);
    fill(
      Path()
        ..moveTo(-4, 0)
        ..lineTo(5, -1)
        ..lineTo(5, 5 + 4 * lift)
        ..quadraticBezierTo(1, 13 + 4 * lift, -3, 7 + 4 * lift)
        ..close(),
      pink,
    );
    c.restore();
    c.save();
    c.translate(-11, -26);
    c.rotate(.2 * stride);
    fill(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-12, -6, -23, 3, -29, 16)
        ..cubicTo(-39, 41, -12, 45, -6, 26)
        ..quadraticBezierTo(3, 11, 0, 0)
        ..close(),
      ears,
    );
    c.restore();
    fill(
      Path()
        ..moveTo(-19, 10)
        ..quadraticBezierTo(-6, 22, 6, 21)
        ..lineTo(-7, 33)
        ..lineTo(-22, 17)
        ..close(),
      violet,
    );
    c.restore();
    c.restore();
  }

  @override
  bool shouldRepaint(_HoundPainter old) =>
      old.motion != motion || old.running != running;
}
