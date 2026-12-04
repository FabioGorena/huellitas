import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const pine = Color(0xff153e35);
const lime = Color(0xffd5ed9a);
const cream = Color(0xfffaf8f0);

ThemeData agendaTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: pine).copyWith(
    primary: pine,
    onPrimary: Colors.white,
    secondaryContainer: lime,
    surface: cream,
    onSurface: const Color(0xff20352e),
  );
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0xffbccbc1)),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: pine,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 23,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: pine,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xffdce3d9)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: outline,
      enabledBorder: outline,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: pine,
      foregroundColor: Colors.white,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: lime,
      height: 68,
    ),
  );
}

class AgendaCover extends StatefulWidget {
  const AgendaCover({super.key, required this.title, required this.detail});
  final String title, detail;

  @override
  State<AgendaCover> createState() => _AgendaCoverState();
}

class _AgendaCoverState extends State<AgendaCover>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  );
  bool? reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final setting = MediaQuery.disableAnimationsOf(context);
    if (reduced != setting) {
      reduced = setting;
      if (setting) {
        controller.value = 1;
      } else {
        controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: pine,
      borderRadius: BorderRadius.circular(28),
    ),
    padding: const EdgeInsets.fromLTRB(22, 25, 12, 25),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 32,
                  height: 1.02,
                  letterSpacing: -1.5,
                  color: cream,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.detail,
                style: const TextStyle(color: lime, fontSize: 15, height: 1.35),
              ),
            ],
          ),
        ),
        GestureDetector(
          excludeFromSemantics: true,
          onTap: () {
            if (reduced == false) controller.forward(from: 0);
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: const Size(105, 112),
              painter: DogPortrait(controller),
            ),
          ),
        ),
      ],
    ),
  );
}

class DogPortrait extends CustomPainter {
  DogPortrait(this.motion) : super(repaint: motion);
  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 128);
    final paint = Paint()..isAntiAlias = true;
    void oval(double x, double y, double w, double h, Color color) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        paint..color = color,
      );
    }

    const apricot = Color(0xfff3a36a);
    const ear = Color(0xffac593b);
    const dark = Color(0xff302e23);
    final wave = math.sin(motion.value * math.pi * 4) * (1 - motion.value);
    canvas.drawCircle(const Offset(61, 68), 48, paint..color = lime);
    canvas.save();
    canvas.translate(61, 72 - 7 * wave.abs());
    canvas.rotate(-0.10 + 0.20 * wave);
    oval(-29, -12, 26, 58, ear);
    oval(31, -10, 23, 56, ear);
    oval(1, -4, 65, 64, apricot);
    oval(-12, -7, 6, 8, dark);
    oval(15, -7, 6, 8, dark);
    oval(-4, 9, 23, 18, cream);
    oval(10, 9, 23, 18, cream);
    oval(3, 3, 13, 9, dark);
    final scarf = Path()
      ..moveTo(-22, 21)
      ..quadraticBezierTo(1, 32, 26, 20)
      ..lineTo(10, 45)
      ..close();
    canvas.drawPath(scarf, paint..color = const Color(0xff337662));
    canvas.restore();
    for (final center in [const Offset(19, 23), const Offset(103, 85)]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(wave * .3);
      final glint = Path()
        ..moveTo(0, -8)
        ..lineTo(2, -2)
        ..lineTo(8, 0)
        ..lineTo(2, 2)
        ..lineTo(0, 8)
        ..lineTo(-2, 2)
        ..lineTo(-8, 0)
        ..lineTo(-2, -2)
        ..close();
      canvas.drawPath(glint, paint..color = cream);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(DogPortrait oldDelegate) => oldDelegate.motion != motion;
}

class AgendaReveal extends StatelessWidget {
  const AgendaReveal({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 390),
      curve: Curves.easeOutCubic,
      builder: (context, amount, content) => Opacity(
        opacity: amount,
        child: Transform.translate(
          offset: Offset(0, (1 - amount) * 18),
          child: content,
        ),
      ),
      child: child,
    );
  }
}
