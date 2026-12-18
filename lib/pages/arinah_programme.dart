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
              child: _ProgrammePage(progress: progress),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgrammePage extends StatelessWidget {
  const _ProgrammePage({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final borderWidth = width * .85;
      final frameHeight = math.max(112.0, borderWidth / 3 + 26);
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Equal space above and below makes the schedule itself centred.
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: frameHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _LiftIn(
                      fraction: _motion(progress, .34, .61),
                      child: const SizedBox(
                        width: 84,
                        height: 28,
                        child: _Art(
                          'programme-rose-sprig',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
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
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (final (index, (time, activity))
                        in _programmeSchedule.indexed) ...[
                      if (index > 0) const SizedBox(height: 14),
                      _LiftIn(
                        fraction: _motion(
                          progress,
                          .49 + index * .12,
                          .64 + index * .115,
                        ),
                        offset: 6,
                        child: _ProgrammeEvent(time: time, activity: activity),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(
                height: frameHeight,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: SizedBox(
                      width: borderWidth,
                      height: borderWidth / 3,
                      child: const _Art(
                        'programme-rose-border',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ProgrammeEvent extends StatelessWidget {
  const _ProgrammeEvent({required this.time, required this.activity});

  final String time;
  final String activity;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        time,
        textAlign: TextAlign.center,
        style: _interface.copyWith(
          color: const Color(0xff67684b),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        activity,
        textAlign: TextAlign.center,
        style: _serif.copyWith(fontSize: 23, fontWeight: FontWeight.w600),
      ),
    ],
  );
}

const _fireflyCore = Color(0xfffffdf7);
const _fireflyHalo = Color(0xfff6afc4);

class _FireflyPainter extends CustomPainter {
  const _FireflyPainter(
    this.progress, {
    required this.position,
    this.staticGlow = false,
  });

  final double progress;
  final Offset position;
  final bool staticGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final rise = Curves.easeOut.transform(progress);
    for (var index = 0; index < 2; index++) {
      final direction = index == 0 ? -1 : 1;
      final shift = staticGlow
          ? Offset(direction * 4, 0)
          : Offset(direction * (4 + 14 * rise), -(22 + index * 11) * rise);
      _dot(canvas, position + shift, 2.1 - index * .35, 1 - progress);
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
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _CalendarChoice(
                      uri: _calendar,
                      name: 'Google Calendar',
                      icon: 'google-calendar',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CalendarChoice(
                      uri: Uri.base.resolve('/arinah-hafiy.ics'),
                      name: 'Apple Calendar',
                      icon: 'apple-calendar',
                    ),
                  ),
                ],
              ),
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
    builder: (context, follow) => OutlinedButton(
      onPressed: follow,
      style: OutlinedButton.styleFrom(
        foregroundColor: _matcha,
        minimumSize: const Size(0, 78),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        side: const BorderSide(color: _tabBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: _interface,
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            '$_artwork/$icon.svg',
            width: 28,
            height: 28,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 6),
          Text(name, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
