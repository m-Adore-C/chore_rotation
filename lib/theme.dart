import 'package:flutter/material.dart';

// ───────────────────────── PALETTE (from the Figma) ─────────────────────────
const cream = Color(0xFFFFF7EA);
const ink = Color(0xFF22222E);
const yellow = Color(0xFFFFCF40);
const coral = Color(0xFFFF6B4F);
const sky = Color(0xFF86CFFB);
const mint = Color(0xFFB9E7C3);
const lilac = Color(0xFFC9B8F5);
const errorInk = Color(0xFFB3261E);
const cardColors = <Color>[yellow, coral, sky, mint, lilac];

// Dark mode: accent cards keep their colours (with dark text); the cream
// background and white cards flip to navy and charcoal.
const darkBg = Color(0xFF15151E);
const darkSurface = Color(0xFF22222E);
const darkError = Color(0xFFFF8A80);

// ───────────────────────── THEME-AWARE COLOURS ─────────────────────────
bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

/// Outline + hard shadow colour.
Color lineColor(BuildContext c) => isDark(c) ? cream : ink;

/// Fill for "white" cards.
Color surfaceColor(BuildContext c) => isDark(c) ? darkSurface : Colors.white;

/// Normal text colour on the page background or on a surface card.
Color textColor(BuildContext c) => isDark(c) ? cream : ink;

/// Softer text for hints and footnotes.
Color mutedColor(BuildContext c) =>
    Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.6);

// "white" and "cream" mean "the surface colour" in both themes.
bool _isSurface(Color c) => c == Colors.white || c == cream;
Color _fill(BuildContext c, Color color) =>
    _isSurface(color) ? surfaceColor(c) : color;

/// Accent cards always use dark text; surface cards follow the theme.
Color _fgFor(BuildContext c, Color color) {
  if (color == ink) return cream;
  if (_isSurface(color)) return textColor(c);
  return ink;
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = dark ? darkBg : cream;
  final fg = dark ? cream : ink;
  final err = dark ? darkError : errorInk;

  OutlineInputBorder ob(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(seedColor: yellow, brightness: b).copyWith(
      primary: fg,
      onPrimary: dark ? ink : cream,
      surface: bg,
      onSurface: fg,
      error: err,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? darkSurface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: ob(fg, 2),
      enabledBorder: ob(fg, 2),
      focusedBorder: ob(fg, 3),
      errorBorder: ob(err, 2),
      focusedErrorBorder: ob(err, 3),
      errorStyle: TextStyle(color: err, fontWeight: FontWeight.w700),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: fg,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(
          color: dark ? ink : cream, fontWeight: FontWeight.w600),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: fg,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: fg),
  );
}

// ───────────────────────── TEXT ─────────────────────────
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        // No explicit colour: it follows the card (or page) it sits on.
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: color,
        ),
      );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w900,
          height: 1.05,
          letterSpacing: -1,
        ),
      );
}

// ───────────────────────── CARDS & BUTTONS ─────────────────────────
class Block extends StatelessWidget {
  const Block({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.shadow = false,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final Color color;
  final bool shadow;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final line = lineColor(context);
    final fg = _fgFor(context, color);
    return Container(
      decoration: BoxDecoration(
        color: _fill(context, color),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: line, width: 2),
        boxShadow:
            shadow ? [BoxShadow(color: line, offset: const Offset(4, 5))] : null,
      ),
      child: Material(
        color: Colors.transparent,
        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg),
        child: IconTheme(
          data: IconThemeData(color: fg),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = coral,
    this.icon,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final fg = enabled ? _fgFor(context, color) : mutedColor(context);
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Material(
        color: enabled
            ? _fill(context, color)
            : (isDark(context) ? Colors.white12 : Colors.black12),
        clipBehavior: Clip.antiAlias,
        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: lineColor(context), width: 2),
        ),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Center(
            child: busy
                ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: _fgFor(context, color)),
                  )
                : IconTheme(
                    data: IconThemeData(color: fg),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800)),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, size: 18),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key});
  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 12,
          backgroundColor: Colors.white,
          color: ink,
        ),
      );
}

// ───────────────────────── LOADING / ERROR / EMPTY ─────────────────────────
class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              SizedBox(
                width: 180,
                child: BigButton(
                    label: 'Retry',
                    icon: Icons.refresh,
                    color: yellow,
                    onPressed: onRetry),
              ),
            ],
          ),
        ),
      );
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = mutedColor(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, size: 44, color: muted),
          const SizedBox(height: 10),
          Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: muted)),
        ],
      ),
    );
  }
}

// ───────────────────────── BOTTOM BAR ─────────────────────────
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _labels = ['Home', 'Duties', 'Ranks', 'Manage'];
  static const _icons = [
    Icons.home_outlined,
    Icons.event_available_outlined,
    Icons.emoji_events_outlined,
    Icons.grid_view_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final off = textColor(context);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: lineColor(context), width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              for (var i = 0; i < _labels.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: _labels[i],
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => onTap(i),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: i == index ? yellow : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // The yellow pill always uses dark ink.
                            Icon(_icons[i],
                                size: 24, color: i == index ? ink : off),
                            const SizedBox(height: 2),
                            Text(
                              _labels[i],
                              style: TextStyle(
                                fontSize: 12,
                                color: i == index ? ink : off,
                                fontWeight: i == index
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── HELPERS ─────────────────────────
Future<bool> confirmDialog(BuildContext context, String title,
    {String? body, String yes = 'Yes'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: lineColor(ctx), width: 2),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Shows a snackbar if a background write fails.
void guard(ScaffoldMessengerState m, Future<void> f) {
  f.catchError((Object e) {
    m.showSnackBar(const SnackBar(
        content: Text('Could not save. Check your connection and try again.')));
  });
}
