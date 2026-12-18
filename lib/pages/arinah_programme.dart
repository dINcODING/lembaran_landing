part of 'arinah_hafiy_page.dart';

const _programmeSchedule = [
  ('2:00 petang', 'Kehadiran Tetamu'),
  ('2:30 petang', 'Majlis Bermula'),
  ('3:00 petang', 'Jamuan'),
  ('4:30 petang', 'Majlis Tamat'),
];

class _ProgrammeTransition extends StatelessWidget {
  const _ProgrammeTransition({
    required this.progress,
    required this.fromCover,
    required this.selected,
    required this.width,
    required this.child,
  });

  final double progress;
  final bool fromCover;
  final bool selected;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress == 0 && !selected) return child;
    final departure = _motion(progress, 0, .44);
    final arrival = _motion(progress, .14, .66);
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: progress == 1,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Opacity(
                opacity: 1 - departure,
                child: Transform.translate(
                  offset: Offset(0, (fromCover ? 12 : -12) * departure),
                  child: child,
                ),
              ),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            width: width,
            child: Opacity(
              opacity: arrival,
              child: _ProgrammePage(
                progress: progress,
                settled: selected && progress == 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgrammePage extends StatelessWidget {
  const _ProgrammePage({required this.progress, required this.settled});

  final double progress;
  final bool settled;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final textWidth = math.min(332.0, width - 52);
      return Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: const Alignment(0, .62),
            child: SizedBox(
              width: width,
              height: math.min(width * 1.26, constraints.maxHeight * .83),
              child: const _Art(
                'programme-wildflowers',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
          if (settled) const _ProgrammeLights(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 26),
              child: SizedBox(
                width: textWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LiftIn(
                      fraction: _motion(progress, .34, .61),
                      offset: 10,
                      child: SizedBox(
                        width: textWidth * .4,
                        height: textWidth * .4 / 3,
                        child: const _Art(
                          'programme-top-sprig',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _LiftIn(
                      fraction: _motion(progress, .43, .66),
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Atur Cara Majlis',
                          textAlign: TextAlign.center,
                          style: _serif.copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    for (final (index, (time, activity))
                        in _programmeSchedule.indexed)
                      _LiftIn(
                        fraction: _motion(
                          progress,
                          .49 + index * .12,
                          .64 + index * .115,
                        ),
                        offset: 6,
                        child: _ProgrammeEvent(
                          time: time,
                          activity: activity,
                          featured: index == 1,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _ProgrammeEvent extends StatelessWidget {
  const _ProgrammeEvent({
    required this.time,
    required this.activity,
    required this.featured,
  });

  final String time;
  final String activity;
  final bool featured;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: featured ? 12 : 9),
    child: Column(
      children: [
        Text(
          time,
          textAlign: TextAlign.center,
          style: _interface.copyWith(
            color: const Color(0xff67684b),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (featured) const SizedBox(width: 30),
            Flexible(
              child: Text(
                activity,
                textAlign: TextAlign.center,
                style: _serif.copyWith(
                  fontSize: featured ? 29 : 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (featured)
              const SizedBox(
                width: 30,
                height: 26,
                child: _Art('programme-bellflower', fit: BoxFit.contain),
              ),
          ],
        ),
      ],
    ),
  );
}

const _fireflyCore = Color(0xfffffdf7);
const _fireflyHalo = Color(0xfff6afc4);

class _FireflyPainter extends CustomPainter {
  const _FireflyPainter(
    this.progress, {
    this.position,
    this.staticGlow = false,
  });

  final double progress;
  final Offset? position;
  final bool staticGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final touch = position;
    if (touch != null) {
      final rise = Curves.easeOut.transform(progress);
      for (var index = 0; index < 2; index++) {
        final direction = index == 0 ? -1 : 1;
        final shift = staticGlow
            ? Offset(direction * 4, 0)
            : Offset(direction * (4 + 14 * rise), -(22 + index * 11) * rise);
        _dot(canvas, touch + shift, 2.1 - index * .35, 1 - progress);
      }
      return;
    }
    for (var index = 0; index < 4; index++) {
      final time = staticGlow ? .48 : (progress + index * .24) % 1;
      final left = index.isEven;
      final x = size.width * (left ? .08 + index * .045 : .91 - index * .025);
      final y = size.height * (.82 - .10 * index - time * .20);
      _dot(
        canvas,
        Offset(x + 7 * math.sin(time * math.pi * 2), y),
        1.5 + index * .19,
        .7 * math.sin(time * math.pi),
      );
    }
  }

  void _dot(Canvas canvas, Offset center, double radius, double intensity) {
    final glowSize = radius * 4.5;
    final glow = RadialGradient(
      colors: [
        _fireflyCore.withValues(alpha: intensity),
        _fireflyHalo.withValues(alpha: intensity * .70),
        _fireflyHalo.withValues(alpha: 0),
      ],
      stops: const [0, .30, 1],
    );
    canvas.drawCircle(
      center,
      glowSize,
      Paint()
        ..shader = glow.createShader(
          Rect.fromCircle(center: center, radius: glowSize),
        ),
    );
    canvas.drawCircle(
      center,
      radius * .55,
      Paint()..color = _fireflyCore.withValues(alpha: intensity),
    );
  }

  @override
  bool shouldRepaint(_FireflyPainter old) =>
      progress != old.progress ||
      position != old.position ||
      staticGlow != old.staticGlow;
}

class _TapFireflies extends StatelessWidget {
  const _TapFireflies({
    required this.position,
    required this.reducedMotion,
    required this.onEnd,
  });

  final Offset position;
  final bool reducedMotion;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: reducedMotion ? 240 : 600),
      onEnd: onEnd,
      builder: (context, progress, _) => CustomPaint(
        painter: _FireflyPainter(
          progress,
          position: position,
          staticGlow: reducedMotion,
        ),
      ),
    ),
  );
}

class _ProgrammeLights extends StatefulWidget {
  const _ProgrammeLights();

  @override
  State<_ProgrammeLights> createState() => _ProgrammeLightsState();
}

class _ProgrammeLightsState extends State<_ProgrammeLights>
    with SingleTickerProviderStateMixin {
  late final _rise = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  Timer? _cycle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _cycle?.cancel();
      _cycle = null;
      _rise.stop();
    } else if (_cycle == null) {
      _rise.forward(from: 0);
      _cycle = Timer.periodic(
        const Duration(seconds: 6),
        (_) => _rise.forward(from: 0),
      );
    }
  }

  @override
  void dispose() {
    _cycle?.cancel();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _rise,
        builder: (context, _) => CustomPaint(
          painter: _FireflyPainter(
            _rise.value,
            staticGlow: MediaQuery.disableAnimationsOf(context),
          ),
        ),
      ),
    ),
  );
}

void _showCalendarChoices(BuildContext context) {
  showDialog<void>(
    context: context,
    barrierColor: const Color(0x40000000),
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => const _CalendarChoices(),
  );
}

class _CalendarChoices extends StatelessWidget {
  const _CalendarChoices();

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: _ivory,
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: _tabBorder),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 9, 18, 19),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Tutup',
                color: _matcha,
                icon: const Icon(Icons.close, size: 20),
              ),
            ),
            Text(
              'Tambah ke Kalendar',
              textAlign: TextAlign.center,
              style: _serif.copyWith(fontSize: 26, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            _CalendarChoice(
              uri: _calendar,
              name: 'Google Calendar',
              icon: 'google-calendar',
            ),
            const Divider(height: 13, color: _tabBorder),
            _CalendarChoice(
              uri: Uri.base.resolve('/arinah-hafiy.ics'),
              name: 'Apple Calendar',
              icon: 'apple-calendar',
            ),
          ],
        ),
      ),
    ),
  );
}

class _CalendarChoice extends StatelessWidget {
  const _CalendarChoice({
    required this.uri,
    required this.name,
    required this.icon,
  });

  final Uri uri;
  final String name;
  final String icon;

  @override
  Widget build(BuildContext context) => Link(
    uri: uri,
    target: LinkTarget.blank,
    builder: (context, follow) => TextButton(
      onPressed: follow,
      style: TextButton.styleFrom(
        foregroundColor: _matcha,
        minimumSize: const Size.fromHeight(50),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: _interface.copyWith(fontSize: 14),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            '$_artwork/$icon.svg',
            width: 28,
            height: 28,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name)),
          const Icon(Icons.chevron_right, size: 17),
        ],
      ),
    ),
  );
}
