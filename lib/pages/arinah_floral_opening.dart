part of 'arinah_hafiy_page.dart';

const _floralOpeningDuration = Duration(milliseconds: 2800);
const _heroMotion = 'intro-floral-hero-motion';
const _foliage = 'intro-floral-foliage';
const _lowerMotion = 'intro-floral-lower-motion';
const _introUpperSpray = 'intro-upper-spray';
const _introLowerSweep = 'intro-lower-sweep';
const _upperGarland = 'botanical-arch-upper';
const _lowerGarland = 'botanical-arch-lower';
const _upperGarlandBounds = Rect.fromLTWH(0, .012, 1, .34);
const _lowerGarlandBounds = Rect.fromLTWH(0, .652, 1, .34);

class _FloralOpening extends StatefulWidget {
  const _FloralOpening({required this.progress});

  final double progress;

  @override
  State<_FloralOpening> createState() => _FloralOpeningState();
}

class _FloralOpeningState extends State<_FloralOpening> {
  final _images = <String, ImageInfo>{};
  final _streams = <String, (ImageStream, ImageStreamListener)>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final configuration = createLocalImageConfiguration(context);
    for (final asset in [
      _heroMotion,
      'intro-bellflower-closed',
      'locket-ah-initials',
      _foliage,
      _lowerMotion,
      _introUpperSpray,
      _introLowerSweep,
      _upperGarland,
      _lowerGarland,
    ]) {
      final stream = AssetImage('$_artwork/$asset.webp').resolve(configuration);
      final previous = _streams[asset];
      if (previous != null && previous.$1.key == stream.key) continue;
      previous?.$1.removeListener(previous.$2);
      final listener = ImageStreamListener((info, synchronous) {
        _images[asset]?.dispose();
        _images[asset] = info;
        if (!synchronous && mounted) setState(() {});
      });
      _streams[asset] = (stream, listener);
      stream.addListener(listener);
    }
  }

  @override
  void dispose() {
    for (final (stream, listener) in _streams.values) {
      stream.removeListener(listener);
    }
    for (final info in _images.values) {
      info.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _FloralPainter(
          widget.progress,
          _images.map((asset, info) => MapEntry(asset, info.image)),
        ),
      ),
    ),
  );
}

// The anchor and bounds are measured in the painted garland, not in the viewport.
class _GarlandBloom {
  const _GarlandBloom(this.anchor, this.bounds, [this.angle = 0]);

  final Offset anchor;
  final Rect bounds;
  final double angle;
}

const _upperBloom = _GarlandBloom(
  Offset(.449, .509),
  Rect.fromLTRB(.412, .503, .488, .598),
);
const _lowerBlooms = [
  _GarlandBloom(
    Offset(.0795, .287),
    Rect.fromLTRB(.063, .274, .115, .369),
    -.44,
  ),
  _GarlandBloom(
    Offset(.9275, .306),
    Rect.fromLTRB(.881, .288, .937, .385),
    .59,
  ),
];

const _foliagePivots = [
  Offset(.23, .84),
  Offset(.90, .58),
  Offset(.17, .69),
  Offset(.40, .885),
];
const _leafPlacement = [.21, .46, .70];
const _leafTurn = [.21, -.19, .27];
const _leafAngle = [.05, -.54, .39];

class _FloralPainter extends CustomPainter {
  _FloralPainter(this.progress, this.images);

  final double progress;
  final Map<String, ui.Image> images;
  final _ink = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final upper = _garlandRect(
      size,
      _upperGarlandBounds,
      1000 / 589,
      Alignment.topCenter,
    );
    final lower = _garlandRect(
      size,
      _lowerGarlandBounds,
      2,
      Alignment.bottomCenter,
    );
    final upperHandoff = _motion(progress, .552, .678);
    final lowerHandoffs = [
      _motion(progress, .614, .751),
      _motion(progress, .692, .826),
    ];
    final upperInk = _openingWash(
      Offset(size.width * .46, size.height * .155),
      size.width * .87,
      size.height * .25,
      _upperInk(progress),
    );
    final lowerLeftInk = _openingWash(
      Offset(size.width * .13, size.height * .84),
      size.width * .69,
      size.height * .215,
      _motion(progress, .392, .830),
    );
    final lowerRightInk = _openingWash(
      Offset(size.width * .87, size.height * .84),
      size.width * .69,
      size.height * .215,
      _motion(progress, .442, .882),
    );
    _paintOpeningSpray(
      canvas,
      size,
      asset: _introUpperSpray,
      bounds: Rect.lerp(
        const Rect.fromLTWH(.034, .046, .348, .226),
        const Rect.fromLTWH(.083, .021, .251, .187),
        _motion(progress, .117, .594),
      )!,
      opacity: 1 - _paintProgress(progress, .466, .674),
      garlandInk: [upperInk],
    );
    _paintOpeningSpray(
      canvas,
      size,
      asset: _introLowerSweep,
      bounds: Rect.lerp(
        const Rect.fromLTWH(.036, .786, .928, .205),
        const Rect.fromLTWH(.006, .813, .988, .183),
        _motion(progress, .297, .752),
      )!,
      opacity: 1 - _paintProgress(progress, .616, .872),
      garlandInk: [lowerLeftInk, lowerRightInk],
    );
    _paintGarland(
      canvas,
      images[_upperGarland],
      upper,
      [_upperBloom],
      [upperHandoff],
      upperInk,
    );
    _paintGarland(
      canvas,
      images[_lowerGarland],
      lower,
      _lowerBlooms,
      lowerHandoffs,
      Path.from(lowerLeftInk)..addPath(lowerRightInk, Offset.zero),
    );
    _paintHero(canvas, size, upper, upperHandoff);
    for (var i = 0; i < _lowerBlooms.length; i++) {
      if (lowerHandoffs[i] < 1) {
        _paintSprig(canvas, size, lower, i, lowerHandoffs[i]);
      }
    }
  }

  void _paintOpeningSpray(
    Canvas canvas,
    Size size, {
    required String asset,
    required Rect bounds,
    required double opacity,
    required List<Path> garlandInk,
  }) {
    final image = images[asset];
    if (image == null || opacity <= 0) return;
    final source = _imageBounds(image);
    final destination = _garlandRect(
      size,
      bounds,
      source.width / source.height,
      Alignment.center,
    );
    canvas.save();
    // Let the growing watercolor take over the spray wherever the garland
    // arrives. Clip the two lower edges independently where they overlap.
    for (final ink in garlandInk) {
      if (ink.getBounds().overlaps(destination)) {
        canvas.clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(Offset.zero & size)
            ..addPath(ink, Offset.zero),
        );
      }
    }
    _drawImage(canvas, image, source, destination, opacity: opacity);
    canvas.restore();
  }

  void _paintGarland(
    Canvas canvas,
    ui.Image? image,
    Rect destination,
    List<_GarlandBloom> flowers,
    List<double> handoffs,
    Path wash,
  ) {
    if (image == null || wash.getBounds().isEmpty) return;
    final base = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(destination);
    for (var i = 0; i < flowers.length; i++) {
      if (handoffs[i] < 1) {
        base.addRect(_within(destination, flowers[i].bounds));
      }
    }
    canvas.save();
    canvas.clipPath(wash);
    canvas.clipPath(base, doAntiAlias: false);
    _drawImage(canvas, image, _imageBounds(image), destination);
    canvas.restore();
  }

  void _paintHero(Canvas canvas, Size size, Rect garland, double handoff) {
    final w = size.width;
    final travel = _motion(progress, .175, .552);
    final target = _at(garland, _upperBloom.anchor);
    final start = Offset(w * .302, size.height * .277);
    final drift = math.sin(math.pi * travel);
    final flower =
        Offset.lerp(start, target, travel)! +
        Offset(-w * .097 * drift, size.height * .047 * drift);
    final tile = lerpDouble(w * .60, garland.width * .110, travel)!;
    final angle = (1 - travel) * (.21 - .45 * drift);
    final stem = Path()
      ..moveTo(
        lerpDouble(w * .86, garland.width * .57, travel)!,
        lerpDouble(size.height * .133, target.dy - w * .146, travel)!,
      )
      ..cubicTo(
        lerpDouble(w * .76, garland.width * .51, travel)!,
        lerpDouble(size.height * .24, target.dy - w * .157, travel)!,
        flower.dx + w * lerpDouble(.13, .010, travel)!,
        flower.dy - w * (.19 - .112 * travel),
        flower.dx,
        flower.dy,
      );
    final metric = stem.computeMetrics().first;
    _paintSuspendedLocket(canvas, size, metric);
    final stemFade = 1 - _motion(progress, .482, .656);
    if (stemFade > 0) {
      _paintStem(canvas, stem, w * lerpDouble(.006, .0035, travel)!, stemFade);
      for (var i = 0; i < _leafPlacement.length; i++) {
        final branch = metric.getTangentForOffset(
          metric.length * _leafPlacement[i],
        )!;
        final lag = _motion(progress, .18 + .032 * i, .562 + .031 * i);
        _paintTile(
          canvas,
          _foliage,
          2,
          i,
          branch.position,
          _foliagePivots[i],
          w * lerpDouble(.274, .083, travel)!,
          _leafAngle[i] +
              _leafTurn[i] * math.sin(lag * math.pi) +
              branch.angle * .095,
          stemFade,
        );
      }
    }
    if (handoff >= 1) return;
    final bloom = _paintProgress(progress, 0, .328);
    const pivot = Offset(.50, .28);
    final paintedBud = images.containsKey('intro-bellflower-closed');
    if (paintedBud && bloom < .085) {
      final next = _paintProgress(bloom, 0, .085);
      if (next > 0) {
        canvas.saveLayer(
          Rect.fromLTRB(
            flower.dx - tile * .30,
            flower.dy - tile * .08,
            flower.dx + tile * .25,
            flower.dy + tile * .60,
          ),
          Paint(),
        );
      }
      _paintTile(
        canvas,
        'intro-bellflower-closed',
        1,
        0,
        flower,
        pivot,
        tile,
        angle,
        1 - next,
      );
      if (next > 0) {
        _paintTile(
          canvas,
          _heroMotion,
          6,
          (bloom * 35).round(),
          flower,
          pivot,
          tile,
          angle,
          next,
          blendMode: BlendMode.plus,
        );
        canvas.restore();
      }
      return;
    }
    _paintBloom(
      canvas,
      _upperGarland,
      garland,
      _upperBloom,
      _heroMotion,
      (bloom * 35).round(),
      flower,
      const Offset(.50, .28),
      tile,
      angle,
      handoff,
    );
  }

  void _paintSuspendedLocket(Canvas canvas, Size size, ui.PathMetric stem) {
    final image = images['locket-ah-initials'];
    final opacity = 1 - _locketHandoff(progress);
    if (image == null || opacity <= 0) return;

    final source = _imageBounds(image);
    final bounds = _openingLocketBounds(size, progress);
    // Leave the hinge, bail and heart in their original proportions. Warp
    // each chain from its endpoint to the unchanged bail below the split.
    const joinFraction = .263;
    final joinY = bounds.top + bounds.height * joinFraction;
    final movingPin = _paintProgress(progress, .48, .78);
    for (final (startX, endX, tipX, stemFraction) in [
      (0.0, .58, .25, .63),
      (.58, 1.0, .83, .21),
    ]) {
      final joint = stem
          .getTangentForOffset(stem.length * stemFraction)!
          .position;
      final tip = Offset(bounds.left + bounds.width * tipX, bounds.top);
      final anchor = Offset.lerp(joint, tip, movingPin)!;
      final shear = (tip.dx - anchor.dx) / (joinY - bounds.top);
      final heightScale = (joinY - anchor.dy) / (joinY - bounds.top);
      canvas.save();
      canvas.translate(anchor.dx - tip.dx, anchor.dy);
      canvas.transform(
        (Matrix4.identity()
              ..setEntry(0, 1, shear)
              ..setEntry(1, 1, heightScale))
            .storage,
      );
      _drawImage(
        canvas,
        image,
        Rect.fromLTRB(
          source.width * startX,
          0,
          source.width * endX,
          source.height * joinFraction,
        ),
        Rect.fromLTRB(
          bounds.left + bounds.width * startX,
          0,
          bounds.left + bounds.width * endX,
          joinY - bounds.top,
        ),
        opacity: opacity,
      );
      canvas.restore();
    }
    _drawImage(
      canvas,
      image,
      Rect.fromLTRB(
        0,
        source.height * joinFraction,
        source.width,
        source.height,
      ),
      Rect.fromLTRB(bounds.left, joinY, bounds.right, bounds.bottom),
      opacity: opacity,
    );
  }

  void _paintSprig(
    Canvas canvas,
    Size size,
    Rect garland,
    int index,
    double handoff,
  ) {
    final phase = index * .080;
    final bloom = _paintProgress(progress, .300 + phase, .593 + phase);
    final travel = _motion(progress, .374 + phase, .614 + phase);
    final sign = index == 0 ? 1.0 : -1.0;
    final paintedBloom = _lowerBlooms[index];
    final target = _at(garland, paintedBloom.anchor);
    final start = Offset(
      size.width * (index == 0 ? .152 : .826),
      size.height * (index == 0 ? .817 : .770),
    );
    final drift = math.sin(math.pi * travel);
    final flower =
        Offset.lerp(start, target, travel)! +
        Offset(sign * size.width * .018 * drift, -size.height * .012 * drift);
    final tile = lerpDouble(size.width * .175, garland.width * .076, travel)!;
    final stemAngle = sign * (.46 - .16 * travel);
    final stemSize = tile * 1.35;
    final leafJoint = (const Offset(.28, .66) - _foliagePivots[3]) * stemSize;
    final cos = math.cos(stemAngle);
    final sin = math.sin(stemAngle);
    final leaf =
        flower +
        Offset(
          leafJoint.dx * cos - leafJoint.dy * sin,
          leafJoint.dx * sin + leafJoint.dy * cos,
        );
    final stemFade = 1 - _motion(progress, .578 + phase, .726 + phase);
    final leafIndex = index == 0 ? 0 : 2;
    _paintTile(
      canvas,
      _foliage,
      2,
      3,
      flower,
      _foliagePivots[3],
      stemSize,
      stemAngle,
      stemFade * .86,
    );
    _paintTile(
      canvas,
      _foliage,
      2,
      leafIndex,
      leaf,
      _foliagePivots[leafIndex],
      tile * .91,
      sign * .86 + .19 * math.sin(math.pi * bloom),
      stemFade * .90,
    );
    _paintBloom(
      canvas,
      _lowerGarland,
      garland,
      paintedBloom,
      _lowerMotion,
      index * 18 + (bloom * 17).round(),
      flower,
      const Offset(.612, .28),
      tile,
      lerpDouble(sign * .24, paintedBloom.angle, travel)!,
      handoff,
    );
  }

  void _paintBloom(
    Canvas canvas,
    String garlandAsset,
    Rect garland,
    _GarlandBloom paintedBloom,
    String atlas,
    int frame,
    Offset anchor,
    Offset pivot,
    double size,
    double angle,
    double handoff,
  ) {
    final image = images[garlandAsset];
    final joining = image != null && handoff > 0;
    if (joining) {
      final crop = _within(garland, paintedBloom.bounds);
      final sprite = Rect.fromLTWH(
        anchor.dx - size * pivot.dx,
        anchor.dy - size * pivot.dy,
        size,
        size,
      );
      // Add premultiplied pixels inside a small layer so a pair of half-opaque
      // matching blooms keeps its full pigment throughout the handoff.
      canvas.saveLayer(crop.expandToInclude(sprite).inflate(2), Paint());
      canvas.save();
      canvas.clipRect(crop, doAntiAlias: false);
      _drawImage(canvas, image, _imageBounds(image), garland, opacity: handoff);
      canvas.restore();
    }
    _paintTile(
      canvas,
      atlas,
      6,
      frame,
      anchor,
      pivot,
      size,
      angle,
      1 - handoff,
      blendMode: joining ? BlendMode.plus : BlendMode.srcOver,
    );
    if (joining) canvas.restore();
  }

  void _paintTile(
    Canvas canvas,
    String asset,
    int columns,
    int index,
    Offset anchor,
    Offset pivot,
    double size,
    double angle,
    double opacity, {
    BlendMode blendMode = BlendMode.srcOver,
  }) {
    final image = images[asset];
    if (image == null || opacity <= 0) return;
    final side = image.width / columns;
    final source = Rect.fromLTWH(
      side * (index % columns),
      side * (index ~/ columns),
      side,
      side,
    );
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(angle);
    _drawImage(
      canvas,
      image,
      source,
      Rect.fromLTWH(-pivot.dx * size, -pivot.dy * size, size, size),
      opacity: opacity,
      blendMode: blendMode,
    );
    canvas.restore();
  }

  void _drawImage(
    Canvas canvas,
    ui.Image image,
    Rect source,
    Rect destination, {
    double opacity = 1,
    BlendMode blendMode = BlendMode.srcOver,
  }) {
    _ink
      ..color = Colors.white.withValues(alpha: opacity)
      ..blendMode = blendMode;
    canvas.drawImageRect(image, source, destination, _ink);
  }

  static Rect _imageBounds(ui.Image image) =>
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

  static void _paintStem(
    Canvas canvas,
    Path stem,
    double width,
    double opacity,
  ) {
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      stem,
      ink
        ..color = const Color(0xff728051).withValues(alpha: opacity)
        ..strokeWidth = width,
    );
    canvas.drawPath(
      stem.shift(Offset(-width * .13, -width * .13)),
      ink
        ..color = const Color(0xffa4af72).withValues(alpha: opacity)
        ..strokeWidth = width * .44,
    );
  }

  @override
  bool shouldRepaint(_FloralPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      !mapEquals(images, oldDelegate.images);
}

Rect _within(Rect box, Rect fractions) => Rect.fromLTWH(
  box.left + fractions.left * box.width,
  box.top + fractions.top * box.height,
  fractions.width * box.width,
  fractions.height * box.height,
);

Offset _at(Rect box, Offset fractions) =>
    box.topLeft + Offset(fractions.dx * box.width, fractions.dy * box.height);

Rect _garlandRect(
  Size size,
  Rect fractions,
  double aspect,
  Alignment alignment,
) {
  final bounds = _within(Offset.zero & size, fractions);
  final width = math.min(bounds.width, bounds.height * aspect);
  return alignment.inscribe(Size(width, width / aspect), bounds);
}

double _paintProgress(double progress, double start, double end) =>
    Interval(start, end, curve: Curves.easeInOutSine).transform(progress);

double _upperInk(double progress) => _paintProgress(progress, .285, .672);

enum _OpeningArea { panel, upper }

class _OpeningPaint extends StatelessWidget {
  const _OpeningPaint({
    required this.progress,
    required this.area,
    required this.child,
  });

  final double progress;
  final _OpeningArea area;
  final Widget child;

  @override
  Widget build(BuildContext context) => progress == 1
      ? child
      : ClipPath(
          clipBehavior: Clip.antiAlias,
          clipper: _PaintEdge(progress, area),
          child: child,
        );
}

class _PaintEdge extends CustomClipper<Path> {
  const _PaintEdge(this.progress, this.area);

  final double progress;
  final _OpeningArea area;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return switch (area) {
      _OpeningArea.panel => _openingWash(
        Offset(w * .31, h * .58),
        w * 1.06,
        h * .70,
        _paintProgress(progress, .525, .968),
      ),
      _OpeningArea.upper => _openingWash(
        Offset(w * .46, h * .155),
        w * .87,
        h * .25,
        _upperInk(progress),
      ),
    };
  }

  @override
  bool shouldReclip(_PaintEdge oldClipper) =>
      progress != oldClipper.progress || area != oldClipper.area;
}

// Sample an irregular watercolor edge once and stretch it with the wash.
const _washSteps = 36;
final _washOutline = List.generate(_washSteps, (step) {
  final angle = step * math.pi * 2 / _washSteps;
  final ripple =
      1 + .039 * math.sin(angle * 7 + .8) + .018 * math.cos(angle * 11);
  return Offset(math.cos(angle) * ripple, math.sin(angle) * ripple);
});

Path _openingWash(Offset origin, double rx, double ry, double progress) {
  if (rx * progress < 1 || ry * progress < 1) return Path();
  Offset at(int index) {
    final point = _washOutline[index % _washSteps];
    return origin + Offset(rx * point.dx, ry * point.dy) * progress;
  }

  final start = (at(_washSteps - 1) + at(0)) / 2;
  final path = Path()..moveTo(start.dx, start.dy);
  for (var i = 0; i < _washSteps; i++) {
    final point = at(i);
    final end = (point + at(i + 1)) / 2;
    path.quadraticBezierTo(point.dx, point.dy, end.dx, end.dy);
  }
  return path..close();
}
