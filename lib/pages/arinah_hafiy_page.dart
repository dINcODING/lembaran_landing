import 'dart:async' show Timer;
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show kIsWeb, mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/link.dart';

import 'arinah_invitation_music.dart';

part 'arinah_floral_opening.dart';
part 'arinah_programme.dart';

const _artwork = 'assets/themes/arinah_hafiy/matcha';
const _ivory = Color(0xfffffbf2);
const _matcha = Color(0xff585b3c);
const _headingOlive = Color(0xff949664);
const _calligraphyOlive = Color(0xff8f8363);
const _strawberry = Color(0xffa63e60);
const _names = 'Arinah & Hafiy';
const _venue = 'Impiana Hotel Senai, Johor';
const _dateLabel = 'Sabtu, 23 Januari 2027';
const _map = 'https://maps.app.goo.gl/RfbAdFZoe1ngkqT57';
const _tabBorder = Color(0xfffbe3e7);
const _eventDay = 23;
const _eventMonth = 1;
const _eventYear = 2027;

final _calendar = Uri.https('calendar.google.com', '/calendar/render', {
  'action': 'TEMPLATE',
  'text': 'Majlis Sarong Cincin $_names',
  'dates': '20270123/20270124',
  'location': _venue,
});
final _waze = Uri.https('www.waze.com', '/ul', {
  'q': _venue,
  'navigate': 'yes',
});

const _serif = TextStyle(
  fontFamily: 'CormorantGaramond',
  color: _matcha,
  height: 1,
);
const _script = TextStyle(
  fontFamily: 'Allura',
  color: _calligraphyOlive,
  height: 1,
);
const _interface = TextStyle(
  fontFamily: 'Montserrat',
  color: _matcha,
  fontSize: 14,
  fontWeight: FontWeight.w600,
);

class ArinahHafiyPage extends StatefulWidget {
  const ArinahHafiyPage({super.key});

  static const route = '/arinah_hafiy';

  @override
  State<ArinahHafiyPage> createState() => _ArinahHafiyPageState();
}

class _ArinahHafiyPageState extends State<ArinahHafiyPage>
    with TickerProviderStateMixin {
  final _stageKey = GlobalKey();
  final _coverDateKey = GlobalKey();
  final _calendarDayKey = GlobalKey();
  final _coverNamesKey = GlobalKey();
  final _calendarNamesKey = GlobalKey();
  late final _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  late final _intro = AnimationController(
    vsync: this,
    duration: _floralOpeningDuration,
  )..addStatusListener(_onIntroStatus);
  // Apply opacity as part of the image draw. This avoids an intermediate
  // viewport-sized layer on each frame of the garden fade.
  late final _paperOpacity = _intro.drive(
    CurveTween(curve: const Interval(.49, .96, curve: Curves.easeInOutSine)),
  );
  late final _gardenOpacity = _intro.drive(
    Tween<double>(begin: .84, end: 0).chain(
      CurveTween(curve: const Interval(.49, .96, curve: Curves.easeInOutSine)),
    ),
  );
  late final _programme = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final _stageAnimation = Listenable.merge([
    _intro,
    _transition,
    _programme,
  ]);
  final _music = ArinahInvitationMusic();

  ({Rect? dateStart, Rect? dateEnd, Rect? namesStart, Rect? namesEnd})?
  _anchors;
  Size? _anchorViewport;

  bool _cover = true;
  bool _introReady = false;
  LocalHistoryEntry? _calendarHistory;
  LocalHistoryEntry? _programmeHistory;
  final _programmeTabFocus = FocusNode();
  bool _programmeSelected = false;
  final _tapOrigins = <int, Offset>{};
  final _tapEffects = <OverlayEntry>{};

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_trackTap);
    if (!kIsWeb) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The one-shot touch ripple keeps Flutter busy, so waiting for an
      // idle-priority task can defer setup until after a guest taps.
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        _music.warmUp();
        for (final asset in [
          'ha-mix',
          'programme-top-sprig',
          'reference-panel',
          'reference-ribbon-left',
          'reference-ribbon-right',
          'reference-butterfly-olive',
          'reference-butterfly-pink',
        ]) {
          precacheImage(AssetImage('$_artwork/$asset.webp'), context);
        }
      });
    });
  }

  void _openInvitation() {
    if (_intro.isAnimating || _introReady) return;
    _music.prepare();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  void _onIntroStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    setState(() => _introReady = true);
    _music.reveal();
  }

  void _openCalendar() {
    _closeProgramme();
    if (!_cover) return;
    final route = ModalRoute.of(context);
    if (route != null) {
      final entry = LocalHistoryEntry(
        onRemove: () {
          _calendarHistory = null;
          if (mounted) _switchTo(cover: true);
        },
      );
      _calendarHistory = entry;
      route.addLocalHistoryEntry(entry);
    }
    _switchTo(cover: false);
  }

  void _openCover() {
    _closeProgramme();
    if (_cover) return;
    final entry = _calendarHistory;
    if (entry != null) {
      entry.remove();
    } else {
      _switchTo(cover: true);
    }
  }

  void _openProgramme() {
    if (_programmeSelected) return;
    final route = ModalRoute.of(context);
    if (route == null) return;
    final entry = LocalHistoryEntry(onRemove: _programmeRemoved);
    _programmeHistory = entry;
    route.addLocalHistoryEntry(entry);
    setState(() => _programmeSelected = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _programme.value = 1;
    } else {
      _programme.forward();
    }
  }

  void _closeProgramme() => _programmeHistory?.remove();

  void _programmeRemoved() {
    _programmeHistory = null;
    if (!mounted) return;
    _programmeTabFocus.unfocus();
    setState(() => _programmeSelected = false);
    if (MediaQuery.disableAnimationsOf(context)) {
      _programme.value = 0;
    } else {
      _programme.reverse();
    }
  }

  void _trackTap(PointerEvent event) {
    if (event is PointerDownEvent && event.buttons == kPrimaryButton) {
      if (ModalRoute.of(context)?.isActive ?? false) {
        _tapOrigins[event.pointer] = event.position;
      }
    } else if (event is PointerMoveEvent) {
      final origin = _tapOrigins[event.pointer];
      if (origin != null && (event.position - origin).distance > 16) {
        _tapOrigins.remove(event.pointer);
      }
    } else if (event is PointerCancelEvent || event is PointerUpEvent) {
      final origin = _tapOrigins.remove(event.pointer);
      if (event is PointerUpEvent && origin != null) {
        _showTapFireflies(event.position);
      }
    }
  }

  void _showTapFireflies(Offset position) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: IgnorePointer(
          child: _TapFireflies(
            position: position,
            reducedMotion: reducedMotion,
            onEnd: () {
              if (_tapEffects.remove(entry)) {
                entry.remove();
                entry.dispose();
              }
            },
          ),
        ),
      ),
    );
    _tapEffects.add(entry);
    overlay.insert(entry);
  }

  void _switchTo({required bool cover}) {
    setState(() => _cover = cover);
    final target = cover ? 0.0 : 1.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _transition.value = target;
    } else {
      final stage = _stageKey.currentContext?.findRenderObject();
      if (stage is RenderBox &&
          stage.hasSize &&
          (!_transition.isAnimating || _anchorViewport != stage.size)) {
        _anchorViewport = stage.size;
        _anchors = (
          dateStart: _textBounds(_coverDateKey, length: 2),
          dateEnd: _textBounds(_calendarDayKey, length: 2),
          namesStart: _textBounds(_coverNamesKey),
          namesEnd: _textBounds(_calendarNamesKey),
        );
      }
      _transition.animateTo(target);
    }
  }

  Rect? _textBounds(GlobalKey key, {int? length}) {
    final stage = _stageKey.currentContext?.findRenderObject();
    final paragraph = key.currentContext?.findRenderObject();
    if (stage is! RenderBox || paragraph is! RenderParagraph) return null;
    Rect bounds = Offset.zero & paragraph.size;
    if (length != null) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: length),
      );
      if (boxes.isEmpty) return null;
      bounds = boxes.first.toRect();
    }
    return Rect.fromPoints(
      paragraph.localToGlobal(bounds.topLeft, ancestor: stage),
      paragraph.localToGlobal(bounds.bottomRight, ancestor: stage),
    );
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_trackTap);
    for (final effect in _tapEffects) {
      effect.remove();
      effect.dispose();
    }
    _tapEffects.clear();
    _programmeTabFocus.dispose();
    _programme.dispose();
    _intro.dispose();
    _transition.dispose();
    _music.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final cardWidth = (viewport.height * .57).clamp(420.0, 520.0);
    final invitation = Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: _CoverTabs.height,
          child: AnimatedBuilder(
            animation: _intro,
            child: _CoverTabs(
              cardWidth: cardWidth,
              onCover: _openCover,
              onCalendar: _openCalendar,
              onProgramme: _openProgramme,
              selectedIndex: _programmeSelected ? 2 : (_cover ? 1 : 0),
              programmeFocus: _programmeTabFocus,
            ),
            builder: (context, tabs) {
              final entrance = _motion(_intro.value, .910, 1);
              if (entrance == 0) return const SizedBox.expand();
              return ClipRect(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: cardWidth,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - entrance)),
                      child: Opacity(
                        opacity: entrance,
                        child: ExcludeFocus(
                          excluding: !_introReady,
                          child: ExcludeSemantics(
                            excluding: !_introReady,
                            child: IgnorePointer(
                              ignoring: !_introReady,
                              child: tabs,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final width = math.min(bounds.maxWidth, cardWidth);
            final coverWidth = math.min(width, bounds.maxHeight / 1.78);
            return AnimatedBuilder(
              animation: _stageAnimation,
              builder: (context, child) {
                final progress = _transition.value;
                final moving = progress > 0 && progress < 1;
                final anchors = _anchorViewport == bounds.biggest
                    ? _anchors
                    : null;
                final start = anchors?.dateStart;
                final end = anchors?.dateEnd;
                final dateTravel = _motion(progress, .17, .76);
                final showFlight =
                    dateTravel > 0 &&
                    dateTravel < 1 &&
                    start != null &&
                    end != null;
                final nameStart = anchors?.namesStart;
                final nameEnd = anchors?.namesEnd;
                final nameProgress = _motion(progress, .31, .77);
                final showNames =
                    nameProgress > 0 &&
                    nameProgress < 1 &&
                    nameStart != null &&
                    nameEnd != null;
                final namesFlight = showNames
                    ? Rect.lerp(nameStart, nameEnd, nameProgress)
                    : null;
                final dateLift = math.sin(math.pi * dateTravel);
                final datePosition = showFlight
                    ? Offset(
                        start.center.dx +
                            (end.center.dx - start.center.dx) *
                                _motion(progress, .17, .48) +
                            math.min(
                                  width * .10,
                                  bounds.maxWidth - end.center.dx - 24,
                                ) *
                                dateLift,
                        start.center.dy +
                            (end.center.dy - start.center.dy) *
                                _motion(progress, .30, .76) -
                            width * .07 * dateLift,
                      )
                    : null;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _ProgrammeTransition(
                      progress: _programme.value,
                      fromCover: _cover,
                      selected: _programmeSelected,
                      width: coverWidth,
                      child: Stack(
                        key: _stageKey,
                        fit: StackFit.expand,
                        children: [
                          Offstage(
                            offstage: progress == 1,
                            child: IgnorePointer(
                              ignoring: !_cover || moving,
                              child: ExcludeSemantics(
                                excluding: !_cover,
                                child: Center(
                                  child: SizedBox(
                                    width: coverWidth,
                                    child: _InvitationCover(
                                      dateKey: _coverDateKey,
                                      namesKey: _coverNamesKey,
                                      hideDigit:
                                          start != null &&
                                          end != null &&
                                          dateTravel > 0,
                                      hideNames:
                                          nameStart != null &&
                                          nameEnd != null &&
                                          nameProgress > 0,
                                      progress: progress,
                                      opening: _intro.value,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Offstage(
                            offstage: progress == 0,
                            child: IgnorePointer(
                              ignoring: _cover || moving,
                              child: ExcludeSemantics(
                                excluding: _cover,
                                child: Center(
                                  child: SizedBox(
                                    width: width,
                                    child: _SaveTheDate(
                                      dayKey: _calendarDayKey,
                                      namesKey: _calendarNamesKey,
                                      hideDigit:
                                          start != null &&
                                          end != null &&
                                          dateTravel < 1,
                                      hideNames:
                                          nameStart != null &&
                                          nameEnd != null &&
                                          nameProgress < 1,
                                      progress: progress,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (namesFlight != null)
                            Positioned(
                              left: namesFlight.left,
                              top: namesFlight.top,
                              width: namesFlight.width,
                              height: namesFlight.height,
                              child: const IgnorePointer(
                                child: ExcludeSemantics(
                                  child: FittedBox(
                                    child: Text(
                                      _names,
                                      key: ValueKey('traveling-names'),
                                      style: _script,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (datePosition != null)
                            Positioned(
                              left: datePosition.dx,
                              top: datePosition.dy,
                              child: FractionalTranslation(
                                translation: const Offset(-.5, -.5),
                                child: IgnorePointer(
                                  child: ExcludeSemantics(
                                    child: Text(
                                      '23',
                                      key: const ValueKey('traveling-date'),
                                      style: _serif.copyWith(
                                        color: Color.lerp(
                                          _matcha,
                                          _strawberry,
                                          dateTravel,
                                        ),
                                        fontSize:
                                            (coverWidth *
                                                    .05 *
                                                    (1 - dateTravel) +
                                                (end?.height ?? 22) *
                                                    dateTravel) *
                                            (1 + .85 * dateLift),
                                        fontWeight: FontWeight.lerp(
                                          FontWeight.w600,
                                          FontWeight.w700,
                                          dateTravel,
                                        ),
                                        fontFeatures: const [
                                          FontFeature.liningFigures(),
                                        ],
                                        letterSpacing: 1.6 * (1 - dateTravel),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_introReady && _music.available)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 6,
                        child: Center(
                          child: SizedBox(
                            width: width,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ListenableBuilder(
                                  listenable: _music,
                                  builder: (context, child) => IconButton(
                                    tooltip: _music.muted
                                        ? 'Hidupkan muzik'
                                        : 'Senyapkan muzik',
                                    onPressed: _music.toggleMute,
                                    style: IconButton.styleFrom(
                                      foregroundColor: _matcha,
                                      backgroundColor: _ivory,
                                      side: const BorderSide(color: _tabBorder),
                                      minimumSize: const Size.square(48),
                                    ),
                                    icon: Icon(
                                      _music.muted
                                          ? Icons.volume_off_outlined
                                          : Icons.volume_up_outlined,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
    return ColoredBox(
      color: _ivory,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Art(
            'invitation-watercolor-paper',
            fit: BoxFit.cover,
            opacity: _paperOpacity,
          ),
          if (!_introReady)
            _Art(
              viewport.width >= viewport.height
                  ? 'intro-garden-wide'
                  : 'intro-garden-portrait',
              fit: BoxFit.cover,
              opacity: _gardenOpacity,
            ),
          invitation,
          if (!_introReady)
            AnimatedBuilder(
              animation: _intro,
              child: Semantics(
                label: 'Buka Jemputan',
                button: true,
                child: TextButton(
                  key: const ValueKey('arinah-open-invitation'),
                  onPressed: _openInvitation,
                  style: TextButton.styleFrom(
                    overlayColor: Colors.transparent,
                    shape: const RoundedRectangleBorder(),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              builder: (context, control) =>
                  _intro.value == 0 ? control! : const SizedBox.expand(),
            ),
        ],
      ),
    );
  }
}

double _motion(double progress, double start, double end) =>
    Interval(start, end, curve: Curves.easeInOutCubic).transform(progress);

class _CoverTabs extends StatelessWidget {
  static const height = 72.0;

  const _CoverTabs({
    required this.cardWidth,
    required this.onCover,
    required this.onCalendar,
    required this.onProgramme,
    required this.selectedIndex,
    required this.programmeFocus,
  });

  final double cardWidth;
  final VoidCallback onCover;
  final VoidCallback onCalendar;
  final VoidCallback onProgramme;
  final int selectedIndex;
  final FocusNode programmeFocus;

  void _showMaps(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: _ivory,
      constraints: BoxConstraints(maxWidth: cardWidth),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: _tabBorder),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pilih Aplikasi Peta',
                textAlign: TextAlign.center,
                style: _serif.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _MapOption(
                      label: 'Waze',
                      uri: _waze,
                      artwork: 'waze-app.jpg',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MapOption(
                      label: 'Google Maps',
                      uri: Uri.parse(_map),
                      artwork: 'google-maps-app.jpg',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ('Kalendar', Icons.calendar_today_outlined, onCalendar, null),
      ('Jemputan', Icons.mail_outline, onCover, null),
      ('Atur Cara', Icons.format_list_bulleted, onProgramme, programmeFocus),
      ('Lokasi', Icons.location_on_outlined, () => _showMaps(context), null),
    ];
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 350),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xfffffdf7).withValues(alpha: .96),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xffe8e3d7)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x20585b3c),
                  blurRadius: 18,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                height: 48,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    IgnorePointer(
                      child: AnimatedAlign(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 330),
                        curve: Curves.easeInOutCubic,
                        alignment: Alignment(-1 + 2 * selectedIndex / 3, 0),
                        child: const FractionallySizedBox(
                          widthFactor: .25,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xfffbe3e7),
                              borderRadius: BorderRadius.all(
                                Radius.circular(28),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (final (index, (name, icon, action, focus))
                            in tabs.indexed)
                          Expanded(
                            child: Tooltip(
                              message: name,
                              excludeFromSemantics: true,
                              child: Semantics(
                                label: name,
                                selected: index < 3
                                    ? index == selectedIndex
                                    : null,
                                child: TextButton(
                                  focusNode: focus,
                                  onPressed: action,
                                  style: TextButton.styleFrom(
                                    foregroundColor: _matcha,
                                    minimumSize: const Size.square(48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: ExcludeSemantics(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(icon, size: 21),
                                        const SizedBox(height: 3),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            name,
                                            maxLines: 1,
                                            style: _serif.copyWith(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Positions are fractions of the full portrait cover, with the art in its
// original aspect ratio. Branches wrap around a separate, live reading area.
const _coverDecorations = <(String, Rect, Alignment)>[
  (_upperGarland, _upperGarlandBounds, Alignment.topCenter),
  (_lowerGarland, _lowerGarlandBounds, Alignment.bottomCenter),
  (
    'reference-ribbon-left',
    Rect.fromLTWH(.139, .277, .23, .295),
    Alignment.topLeft,
  ),
  (
    'reference-ribbon-right',
    Rect.fromLTWH(.711, .581, .23, .168),
    Alignment.centerRight,
  ),
  (
    'reference-butterfly-olive',
    Rect.fromLTWH(.241, .060, .095, .077),
    Alignment.topCenter,
  ),
  (
    'reference-butterfly-pink',
    Rect.fromLTWH(.795, .636, .106, .084),
    Alignment.topCenter,
  ),
];

class _InvitationCover extends StatelessWidget {
  const _InvitationCover({
    required this.dateKey,
    required this.namesKey,
    required this.hideDigit,
    required this.hideNames,
    required this.progress,
    required this.opening,
  });

  final GlobalKey dateKey;
  final GlobalKey namesKey;
  final bool hideDigit;
  final bool hideNames;
  final double progress;
  final double opening;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = math.min(constraints.maxHeight, width * 2.1);
      final size = Size(width, height);
      final artworkScale = 1 - _motion(progress, 0, .43);
      return SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: _OpeningPaint(
                progress: opening,
                area: _OpeningArea.panel,
                child: Transform.scale(
                  scale: artworkScale,
                  alignment: const Alignment(0, .26),
                  child: Stack(
                    children: [
                      _coverPosition(
                        size,
                        const Rect.fromLTWH(.07, .155, .86, .69),
                        Opacity(
                          opacity: .90 * (1 - _motion(progress, .27, .45)),
                          child: const _Art(
                            'reference-panel',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: RepaintBoundary(
                key: const ValueKey('cover-decorations'),
                child: Stack(
                  children: [
                    if (opening < 1)
                      Positioned.fill(child: _FloralOpening(progress: opening)),
                    Positioned.fill(
                      child: _OpeningPaint(
                        progress: opening,
                        area: _OpeningArea.upper,
                        child: Opacity(
                          opacity: 1 - _motion(progress, .42, .70),
                          child: Stack(
                            children: [
                              for (final (asset, rect, alignment)
                                  in _coverDecorations)
                                if (asset == 'reference-butterfly-olive' ||
                                    opening == 1 &&
                                        (asset == _upperGarland ||
                                            asset == _lowerGarland))
                                  _coverPosition(
                                    size,
                                    rect,
                                    _Art(
                                      asset,
                                      fit: BoxFit.contain,
                                      alignment: alignment,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: _OpeningPaint(
                        progress: opening,
                        area: _OpeningArea.panel,
                        child: Transform.scale(
                          scale: artworkScale,
                          alignment: const Alignment(0, .26),
                          child: Stack(
                            children: [
                              for (final (asset, rect, alignment)
                                  in _coverDecorations)
                                if (asset.startsWith('reference-ribbon') ||
                                    asset == 'reference-butterfly-pink')
                                  _coverPosition(
                                    size,
                                    rect,
                                    _Art(
                                      asset,
                                      fit: BoxFit.contain,
                                      alignment: alignment,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (opening < .145)
              Positioned.fill(
                child: IgnorePointer(
                  child: _OpeningTapCue(size: size, opening: opening),
                ),
              ),
            Positioned.fill(
              child: _CoverLettering(
                size: size,
                dateKey: dateKey,
                namesKey: namesKey,
                hideDigit: hideDigit,
                hideNames: hideNames,
                progress: progress,
                opening: opening,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _OpeningTapCue extends StatefulWidget {
  const _OpeningTapCue({required this.size, required this.opening});

  final Size size;
  final double opening;

  @override
  State<_OpeningTapCue> createState() => _OpeningTapCueState();
}

class _OpeningTapCueState extends State<_OpeningTapCue>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1550),
  );
  Timer? _pulseTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulseTimer?.cancel();
      _pulseTimer = null;
      _pulse.reset();
    } else if (_pulseTimer == null) {
      _pulse.forward(from: 0);
      _pulseTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        if (widget.opening == 0) _pulse.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locket = _openingLocketBounds(widget.size, widget.opening);
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: locket.bottom - 28,
          child: ExcludeSemantics(
            child: Opacity(
              opacity: 1 - _motion(widget.opening, .03, .145),
              child: SizedBox(
                width: 140,
                height: 106,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, child) {
                        final wave = math.sin(math.pi * _pulse.value);
                        return Transform.scale(
                          scale: 1 + .16 * wave,
                          child: Opacity(
                            opacity: .72 + .26 * wave,
                            child: child,
                          ),
                        );
                      },
                      child: const SizedBox.square(
                        dimension: 106,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Color(0xfffffdf7),
                                Color(0xedfffdf7),
                                Color(0x00fffdf7),
                              ],
                              stops: [0, .53, 1],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'TEKAN SINI',
                      style: _serif.copyWith(
                        color: const Color(0xff282c1d),
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Keep the heart upright as the chain follows the curved stem above it.
Rect _openingLocketBounds(Size size, double opening) {
  final lift = _paintProgress(opening, .49, .72);
  final width = size.width * (.72 - .055 * lift);
  final height = width * 1433 / 1098;
  return Rect.fromLTWH(
    (size.width - width) / 2,
    size.height * .509 - height * .68 - size.width * .045 * lift,
    width,
    height,
  );
}

double _locketHandoff(double progress) => _paintProgress(progress, .545, .80);

Positioned _coverPosition(Size size, Rect proportions, Widget child) =>
    Positioned.fromRect(
      rect: Rect.fromLTWH(
        size.width * proportions.left,
        size.height * proportions.top,
        size.width * proportions.width,
        size.height * proportions.height,
      ),
      child: child,
    );

class _CoverLettering extends StatelessWidget {
  const _CoverLettering({
    required this.size,
    required this.dateKey,
    required this.hideDigit,
    required this.namesKey,
    required this.hideNames,
    required this.progress,
    required this.opening,
  });

  final GlobalKey dateKey;
  final bool hideDigit;
  final GlobalKey namesKey;
  final bool hideNames;
  final double progress;
  final double opening;

  final Size size;

  @override
  Widget build(BuildContext context) {
    final width = size.width;
    final settle = _paintProgress(opening, .525, .821);
    const monogramAspect = 931 / 1012;
    final coverHeight = math.min(
      size.height * .136,
      width * .34 / monogramAspect,
    );
    final monogramHeight = coverHeight * lerpDouble(1.45, 1, settle)!;
    final monogramWidth = monogramHeight * monogramAspect;

    return Stack(
      children: [
        _coverPosition(
          size,
          Rect.fromCenter(
            center: Offset(.5, lerpDouble(.465, .445, settle)!),
            width: monogramWidth / width,
            height: monogramHeight / size.height,
          ),
          _LiftIn(
            fraction: 1 - _motion(progress, .10, .36),
            offset: -8,
            child: Opacity(
              opacity: _locketHandoff(opening),
              child: Image.asset(
                '$_artwork/ha-mix.webp',
                color: _matcha,
                colorBlendMode: BlendMode.srcIn,
                key: const ValueKey('cover-monogram'),
                fit: BoxFit.contain,
                excludeFromSemantics: opening == 0,
                semanticLabel: 'Monogram Arinah dan Hafiy',
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Offstage(
            offstage: opening == 0,
            child: ExcludeSemantics(
              excluding: opening < 1,
              child: Opacity(
                opacity: _motion(opening, .821, .94),
                child: Stack(
                  children: [
                    _coverPosition(
                      size,
                      const Rect.fromLTWH(.28, .279, .44, .09),
                      _LiftIn(
                        fraction: 1 - _motion(progress, .05, .33),
                        offset: -8,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'MAJLIS',
                                style: _serif.copyWith(
                                  color: _headingOlive,
                                  fontSize: width * .065,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: width * .012,
                                ),
                              ),
                              SizedBox(height: width * .020),
                              Text(
                                'Sarong Cincin',
                                style: _script.copyWith(fontSize: width * .085),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _coverPosition(
                      size,
                      const Rect.fromLTWH(.19, .549, .62, .074),
                      Semantics(
                        header: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _names,
                            key: namesKey,
                            style: _script.copyWith(
                              fontSize: width * .118,
                              color: hideNames
                                  ? Colors.transparent
                                  : _calligraphyOlive,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _coverPosition(
                      size,
                      const Rect.fromLTWH(.31, .632, .38, .047),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          key: dateKey,
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '23',
                                style: hideDigit
                                    ? const TextStyle(color: Colors.transparent)
                                    : null,
                              ),
                              TextSpan(
                                text: ' . 01 . 2027',
                                style: TextStyle(
                                  color: _matcha.withValues(
                                    alpha: 1 - _motion(progress, .08, .23),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          style: _serif.copyWith(
                            fontSize: width * .05,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.liningFigures()],
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SaveTheDate extends StatelessWidget {
  const _SaveTheDate({
    required this.dayKey,
    required this.hideDigit,
    required this.namesKey,
    required this.hideNames,
    required this.progress,
  });

  final GlobalKey dayKey;
  final bool hideDigit;
  final GlobalKey namesKey;
  final bool hideNames;
  final double progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: _LiftIn(
              fraction: _motion(progress, .46, .97),
              offset: 0,
              child: const _Art('calendar-illustration-v2'),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              width * .13,
              constraints.maxHeight * .14,
              width * .13,
              constraints.maxHeight * .19,
            ),
            child: Column(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: width * .74,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LiftIn(
                            fraction: _motion(progress, .61, .93),
                            child: const _ArchedTitle(),
                          ),
                          SizedBox(height: width * .032),
                          _LiftIn(
                            fraction: _motion(progress, .63, .94),
                            child: Text(
                              'Januari 2027',
                              style: _script.copyWith(fontSize: width * .093),
                            ),
                          ),
                          SizedBox(height: width * .039),
                          _MonthGrid(
                            dayKey: dayKey,
                            hideDigit: hideDigit,
                            progress: progress,
                          ),
                          SizedBox(height: width * .065),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _names,
                              key: namesKey,
                              style: _script.copyWith(
                                fontSize: width * .12,
                                color: hideNames
                                    ? Colors.transparent
                                    : _calligraphyOlive,
                              ),
                            ),
                          ),
                          SizedBox(height: width * .052),
                          _LiftIn(
                            fraction: _motion(progress, .72, .98),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _dateLabel,
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: _serif.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.liningFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _LiftIn(
                            fraction: _motion(progress, .72, .98),
                            child: Text(
                              _venue,
                              textAlign: TextAlign.center,
                              style: _serif.copyWith(
                                fontSize: 21,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _LiftIn(
                  fraction: _motion(progress, .77, 1),
                  child: Semantics(
                    label: 'Tambah ke Kalendar',
                    child: OutlinedButton(
                      key: const ValueKey('arinah-add-to-calendar'),
                      onPressed: () => _showCalendarChoices(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _ivory,
                        foregroundColor: _matcha,
                        side: const BorderSide(color: _matcha),
                        fixedSize: const Size.square(48),
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: SvgPicture.asset(
                        '$_artwork/calendar-plus.svg',
                        width: 24,
                        height: 24,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _ArchedTitle extends StatelessWidget {
  const _ArchedTitle();

  @override
  Widget build(BuildContext context) {
    const title = 'SAVE THE DATE';
    return Semantics(
      header: true,
      label: title,
      excludeSemantics: true,
      child: SizedBox(
        width: 224,
        height: 39,
        child: LayoutBuilder(
          builder: (context, box) {
            final step = box.maxWidth / title.length;
            return Stack(
              children: [
                for (var index = 0; index < title.length; index++)
                  Positioned(
                    left: step * index,
                    top: math.pow((index - 6) / 6, 2).toDouble() * 13,
                    width: step,
                    child: Transform.rotate(
                      angle: (index - 6) * .055,
                      child: Text(
                        title[index],
                        textAlign: TextAlign.center,
                        style: _serif.copyWith(
                          color: _headingOlive,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.dayKey,
    required this.hideDigit,
    required this.progress,
  });

  final GlobalKey dayKey;
  final bool hideDigit;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final first = DateTime(_eventYear, _eventMonth).weekday % 7;
    final total = DateUtils.getDaysInMonth(_eventYear, _eventMonth);
    final weeks = (first + total + 6) ~/ 7;
    final markedWeek = (first + _eventDay - 1) ~/ 7;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 355),
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              for (final day in weekdays)
                _LiftIn(
                  fraction: _motion(progress, .72, .99),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: _interface,
                    ),
                  ),
                ),
            ],
          ),
          for (var row = 0; row < weeks; row++)
            TableRow(
              children: [
                for (var col = 0; col < 7; col++)
                  _CalendarDay(
                    day: row * 7 + col - first + 1,
                    total: total,
                    dayKey: dayKey,
                    hideDigit: hideDigit,
                    progress: progress,
                    visibility: _motion(
                      progress,
                      .50 + (row - markedWeek).abs() * .068,
                      .78 + (row - markedWeek).abs() * .069,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.total,
    required this.dayKey,
    required this.hideDigit,
    required this.progress,
    required this.visibility,
  });

  final int day;
  final int total;
  final GlobalKey dayKey;
  final bool hideDigit;
  final double progress;
  final double visibility;

  @override
  Widget build(BuildContext context) {
    if (day < 1 || day > total) return const SizedBox(height: 35);
    final marked = day == _eventDay;
    return Semantics(
      selected: marked ? true : null,
      label: marked ? _dateLabel : null,
      excludeSemantics: marked,
      child: SizedBox(
        height: 35,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (marked)
              ClipPath(
                clipper: _RingReveal(_motion(progress, .76, .99)),
                child: SvgPicture.asset(
                  '$_artwork/date-ring.svg',
                  width: 34,
                  height: 32,
                  excludeFromSemantics: true,
                ),
              ),
            Text(
              '$day',
              key: marked ? dayKey : null,
              style: _serif.copyWith(
                color: (marked ? _strawberry : _matcha).withValues(
                  alpha: marked && hideDigit ? 0 : visibility,
                ),
                fontSize: 22,
                fontWeight: marked ? FontWeight.w700 : FontWeight.w500,
                fontFeatures: const [FontFeature.liningFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiftIn extends StatelessWidget {
  const _LiftIn({required this.fraction, required this.child, this.offset = 9});

  final double fraction;
  final double offset;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: fraction,
    child: Transform.translate(
      offset: Offset(0, offset * (1 - fraction)),
      child: child,
    ),
  );
}

class _RingReveal extends CustomClipper<Path> {
  const _RingReveal(this.fraction);

  final double fraction;

  @override
  Path getClip(Size size) {
    if (fraction == 1) return Path()..addRect(Offset.zero & size);
    final center = size.center(Offset.zero);
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.longestSide),
        -math.pi / 2,
        2 * math.pi * fraction,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(_RingReveal oldClipper) => oldClipper.fraction != fraction;
}

class _MapOption extends StatelessWidget {
  const _MapOption({
    required this.label,
    required this.uri,
    required this.artwork,
  });

  final String label;
  final Uri uri;
  final String artwork;

  @override
  Widget build(BuildContext context) => Link(
    uri: uri,
    target: LinkTarget.blank,
    builder: (context, followLink) => OutlinedButton(
      onPressed: followLink,
      style: OutlinedButton.styleFrom(
        foregroundColor: _matcha,
        minimumSize: const Size(0, 78),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        side: const BorderSide(color: _tabBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: _interface,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              '$_artwork/$artwork',
              width: 28,
              height: 28,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Art extends StatelessWidget {
  const _Art(
    this.file, {
    this.fit = BoxFit.fill,
    this.alignment = Alignment.center,
    this.opacity,
  });

  final String file;
  final BoxFit fit;
  final Alignment alignment;
  final Animation<double>? opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: Image.asset(
        '$_artwork/$file.webp',
        fit: fit,
        alignment: alignment,
        opacity: opacity,
        excludeFromSemantics: true,
      ),
    ),
  );
}
