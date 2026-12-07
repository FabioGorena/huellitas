import 'package:material_ui/material_ui.dart';

import 'mascot.dart';

const pine = Color(0xff422762);
const lime = Color(0xffddf192);
const cream = Color(0xfffaf8f5);
const lilac = Color(0xffd2b9f6);
const ink = Color(0xff302337);
const muted = Color(0xff685f6d);
const edge = Color(0xffe1dbe4);
const paper = Color(0xfffffdfa);

RoundedRectangleBorder rounded(double radius) =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

ThemeData agendaTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: pine).copyWith(
    primary: pine,
    onPrimary: Colors.white,
    secondary: const Color(0xff625281),
    secondaryContainer: const Color(0xffe8dafb),
    onSecondaryContainer: pine,
    surface: paper,
    onSurface: ink,
    onSurfaceVariant: muted,
    outlineVariant: edge,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  const title = TextStyle(
    color: ink,
    fontSize: 25,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
  );
  const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: color, width: width),
      );
  return base.copyWith(
    scaffoldBackgroundColor: cream,
    textTheme: base.textTheme.copyWith(
      headlineSmall: title,
      titleMedium: const TextStyle(
        color: ink,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      titleTextStyle: title,
    ),
    cardTheme: CardThemeData(
      color: paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: rounded(22).copyWith(side: const BorderSide(color: edge)),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      iconColor: pine,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xfffaf7fc),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      prefixIconColor: muted,
      labelStyle: const TextStyle(color: muted),
      floatingLabelStyle: const TextStyle(
        color: pine,
        fontWeight: FontWeight.bold,
      ),
      border: border(edge),
      enabledBorder: border(edge),
      focusedBorder: border(pine, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: pine,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: rounded(16),
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: pine,
        backgroundColor: paper,
        side: const BorderSide(color: edge, width: 1.4),
        minimumSize: const Size(48, 50),
        shape: rounded(16),
        textStyle: label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: pine,
        minimumSize: const Size(48, 44),
        textStyle: label,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: pine,
      foregroundColor: Colors.white,
      shape: rounded(18),
      elevation: 3,
      extendedTextStyle: label,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: paper,
      indicatorColor: lilac,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
          color: ink,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: paper,
      selectedColor: lime,
      shape: const StadiumBorder(),
      side: const BorderSide(color: edge),
      labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w600),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      shape: rounded(26),
      titleTextStyle: title,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: paper,
      shape: rounded(26),
      headerBackgroundColor: pine,
      headerForegroundColor: Colors.white,
      dayBackgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? pine : null,
      ),
      todayBorder: const BorderSide(color: pine, width: 1.5),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: paper,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      behavior: SnackBarBehavior.floating,
      shape: rounded(16),
    ),
  );
}

/// Split editorial cover for wide screens, compact banner on phones.
class WelcomeCover extends StatelessWidget {
  const WelcomeCover({super.key, required this.wide, required this.running});
  final bool wide, running;
  @override
  Widget build(BuildContext context) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.pets, color: pine, size: 23),
        const SizedBox(width: 9),
        Text(
          'Huellitas',
          style: TextStyle(
            fontSize: wide ? 30 : 24,
            fontWeight: FontWeight.w900,
            color: pine,
            letterSpacing: -1.3,
          ),
        ),
      ],
    );
    final art = Hound(running: running);
    final caption = Text(
      'La agenda de salud de tus mascotas',
      style: TextStyle(
        color: ink,
        fontSize: wide ? 36 : 22,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: wide ? -1.6 : -.6,
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: lilac,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: EdgeInsets.all(wide ? 30 : 18),
      child: wide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                brand,
                Expanded(child: art),
                caption,
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: brand,
                      ),
                      const SizedBox(height: 14),
                      caption,
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 112, height: 99, child: art),
              ],
            ),
    );
  }
}

class AgendaCover extends StatelessWidget {
  const AgendaCover({super.key, required this.title, required this.detail});
  final String title, detail;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: lilac,
      borderRadius: BorderRadius.circular(24),
    ),
    padding: const EdgeInsets.fromLTRB(22, 18, 6, 18),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 30,
                  height: 1.04,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.3,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                detail,
                style: const TextStyle(
                  color: pine,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 114, height: 94, child: Hound()),
      ],
    ),
  );
}

class AgendaReveal extends StatelessWidget {
  const AgendaReveal({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, content) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: content,
        ),
      ),
      child: child,
    );
  }
}

class DateFieldButton extends StatelessWidget {
  const DateFieldButton({
    super.key,
    required this.label,
    required this.value,
    required this.onPressed,
  });
  final String label;
  final DateTime? value;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    onPressed: onPressed,
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: const Color(0xffeee4fb),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.calendar_today_outlined, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: value == null ? ink : muted,
                  fontSize: value == null ? 14 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (value != null)
                Text(
                  MaterialLocalizations.of(context).formatShortDate(value!),
                  style: const TextStyle(
                    color: ink,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, size: 18),
      ],
    ),
  );
}

class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.icon,
  });
  final String label, value;
  final List<String> options;
  final IconData icon;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      onPressed: () async {
        final choice = await showModalBottomSheet<String>(
          context: context,
          useSafeArea: true,
          showDragHandle: true,
          builder: (sheet) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: Text(
                    label,
                    style: Theme.of(sheet).textTheme.headlineSmall,
                  ),
                ),
                for (final item in options)
                  ListTile(
                    shape: rounded(14),
                    selected: item == value,
                    selectedTileColor: const Color(0xffeee4fb),
                    title: Text(item),
                    trailing: item == value
                        ? const Icon(Icons.check_circle)
                        : null,
                    onTap: () => Navigator.pop(sheet, item),
                  ),
              ],
            ),
          ),
        );
        if (context.mounted && choice != null) onChanged(choice);
      },
      child: Row(
        children: [
          Icon(icon, size: 21),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: muted)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.expand_more),
        ],
      ),
    );
  }
}
