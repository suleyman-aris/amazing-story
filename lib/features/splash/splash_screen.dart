import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'book_painter.dart';
import 'starfield.dart';

/// Splash shown on every launch (PRD 7.0, "Splash ekranı" spec).
///
/// Runs [prepare] (database, settings, which screen comes next) while the
/// ~3.2 s animation plays. If preparing takes longer, the last frame waits.
/// A tap skips the animation; with "reduce motion" everything is shown
/// still and the app moves on after 600 ms.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.prepare});

  /// Returns the screen to show after the splash.
  final Future<Widget> Function() prepare;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const totalMs = 3400.0;
  static const holdMs = 3000.0; // last frame before the exit (step 4)
  static const hold = holdMs / totalMs;

  static const _background = Color(0xFF0F1220);
  static const _text = Color(0xFFF2F3FA);
  static const _amber = Color(0xFFF5B84B);
  static const _line = Color(0xFF2B3050);
  static const _barTrack = Color(0xFF1B1F33);
  static const _signature = Color(0xFFA9AEC9);

  static const _enter = Cubic(0.2, 0.8, 0.2, 1);
  static const _barCurve = Cubic(0.6, 0, 0.2, 1);

  static const title = 'Amazing Story';

  /// The intro, 0 → 3400 ms (exit included).
  late final AnimationController _main = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3400));

  /// Clock for the endless effects (stars, sparks, halo breathing). Its
  /// length is a common multiple of their periods (3.2, 2.6, 3.6 s), so
  /// the loop restarts without a jump.
  late final AnimationController _loop = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 374400));

  bool _started = false;
  bool _still = false;
  bool _reachedHold = false;
  bool _exiting = false;
  bool _navigated = false;
  Widget? _next;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    try {
      _next = await widget.prepare();
    } catch (e, st) {
      debugPrint('Splash prepare failed: $e\n$st');
      _next = const _PrepareFailed();
    }
    _maybeExit();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.of(context).disableAnimations;
    if (_still) {
      _main.value = hold;
      Future<void>.delayed(const Duration(milliseconds: 600), _onHold);
    } else {
      _loop.repeat();
      _main.animateTo(hold).whenCompleteOrCancel(_onHold);
    }
  }

  @override
  void dispose() {
    _main.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _onHold() {
    _reachedHold = true;
    _maybeExit();
  }

  void _maybeExit() {
    if (!mounted || !_reachedHold || _next == null || _exiting) return;
    _exiting = true;
    if (_still) {
      _go();
    } else {
      _main.animateTo(1).whenCompleteOrCancel(_go);
    }
  }

  /// Tap: go straight on if ready, else jump to the last frame and wait.
  void _skip() {
    if (_next != null) {
      _go();
    } else if (!_reachedHold) {
      _main.value = hold; // cancels the intro → _onHold
    }
  }

  void _go() {
    if (_navigated || !mounted) return;
    _navigated = true;
    final next = _next!;
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, _, _) => next,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ));
  }

  /// Progress (0–1) of the part of the timeline between [fromMs] and [toMs].
  double _iv(double fromMs, double toMs, [Curve curve = _enter]) {
    final t = ((_main.value * totalMs - fromMs) / (toMs - fromMs)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  double get _seconds =>
      _loop.value * _loop.duration!.inMilliseconds / 1000;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _background,
      ),
      child: Scaffold(
        backgroundColor: _background,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _skip,
          child: LayoutBuilder(
            builder: (context, box) => AnimatedBuilder(
              animation: Listenable.merge([_main, _loop]),
              builder: (context, _) => _frame(box.biggest),
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame(Size size) {
    // Book centre a bit above the middle of the screen.
    final bookCentre = Offset(size.width / 2, size.height * 0.40);
    final bookTop = bookCentre.dy - 40;
    final exit = _iv(holdMs, totalMs, Curves.easeIn);

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: StarfieldPainter(
                seconds: _seconds,
                sparkOrigin: Offset(bookCentre.dx, bookTop + 84),
                sparksVisible: _main.value * totalMs >= 1400 && exit < 1,
                still: _still,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 1 - exit,
            child: Transform.scale(
              scale: 1 + 0.06 * exit,
              child: Stack(
                children: [
                  _halo(bookCentre),
                  _book(bookCentre),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: bookTop + 80 + 28,
                    child: Column(
                      children: [
                        _title(),
                        const SizedBox(height: 14),
                        _appLine(),
                      ],
                    ),
                  ),
                  _loadingBar(),
                  _signatureLine(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _halo(Offset centre) {
    final intro = _iv(500, 1400);
    // Breathing starts when the intro is over (1.4 s), from its rest state.
    final b = _seconds < 1.4
        ? 0.0
        : 0.5 - 0.5 * cos((_seconds - 1.4) / 3.6 * 2 * pi);
    final scale = (0.4 + 0.6 * intro) * (1 + 0.12 * b);
    final opacity = intro * (0.9 - 0.35 * b);
    return Positioned(
      left: centre.dx - 85,
      top: centre.dy - 85,
      width: 170,
      height: 170,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: scale,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x4DF5B84B), Color(0x00F5B84B)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _book(Offset centre) {
    final t = _iv(150, 850);
    return Positioned(
      left: centre.dx - 52,
      top: centre.dy - 40,
      width: 104,
      height: 80,
      child: Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: Transform.scale(
            scale: 0.85 + 0.15 * t,
            child: CustomPaint(
              painter: BookPainter(
                outline: _iv(200, 1300),
                spine: _iv(500, 1600),
                lines: _iv(900, 1900),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _title() {
    final style = const TextStyle(
      fontFamily: 'Lora',
      fontSize: 40,
      fontWeight: FontWeight.w600,
      color: _text,
      height: 1.2,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < title.length; i++)
          _letter(title[i], _iv(1100 + i * 50.0, 1700 + i * 50.0), style),
      ],
    );
  }

  Widget _letter(String ch, double t, TextStyle style) {
    Widget letter = Text(ch, style: style);
    final blur = 8 * (1 - t);
    if (blur > 0.05) {
      letter = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: letter,
      );
    }
    return Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: letter),
    );
  }

  Widget _appLine() {
    final t = _iv(2000, 2600);
    const spacing = 13 * 0.42;
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - t)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 28, height: 1, color: _line),
            const SizedBox(width: 12),
            // Letter spacing also follows the last letter: pad the left
            // side the same amount so "APP" stays centred.
            const SizedBox(width: spacing),
            Text(
              'APP',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: spacing,
                color: _amber,
              ),
            ),
            const SizedBox(width: 12),
            Container(width: 28, height: 1, color: _line),
          ],
        ),
      ),
    );
  }

  Widget _loadingBar() {
    final t = _iv(300, 2900, _barCurve);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 52 + 16 + 20,
      child: Center(
        child: SizedBox(
          width: 96,
          height: 2,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: _barTrack)),
              Positioned.fill(
                child: Transform.scale(
                  scaleX: t,
                  alignment: Alignment.centerLeft,
                  child: const ColoredBox(color: _amber),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _signatureLine() {
    final t = _iv(2300, 3000);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 52,
      child: Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - t)),
          child: Text(
            'Süleyman Ariş tarafından geliştirilmiştir',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: 'Inter', fontSize: 12, color: _signature),
          ),
        ),
      ),
    );
  }
}

/// Shown only if preparing the app failed (should not happen).
class _PrepareFailed extends StatelessWidget {
  const _PrepareFailed();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Uygulama açılamadı. Kapatıp yeniden açmayı dene.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
}
