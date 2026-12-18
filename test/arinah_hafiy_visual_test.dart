import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembaran_landing/pages/arinah_hafiy_page.dart';

void main() {
  const themeAssets = 'assets/themes/arinah_hafiy';
  const sizes = [
    Size(1920, 1080),
    Size(1440, 900),
    Size(1366, 768),
    Size(768, 1024),
    Size(430, 932),
    Size(390, 844),
    Size(390, 640),
    Size(360, 800),
    Size(320, 720),
  ];
  final output = Platform.environment['ARINAH_QA_DIRECTORY'];

  for (final size in sizes) {
    final viewport = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets('invitation renders at $viewport', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);

      final boundary = GlobalKey();
      await tester.runAsync(() async {
        for (final (family, path) in [
          ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
          ('Allura', 'assets/fonts/Allura-Regular.ttf'),
          ('Montserrat', '$themeAssets/fonts/Montserrat.ttf'),
          ('Lora', '$themeAssets/fonts/Lora.ttf'),
          ('CormorantGaramond', '$themeAssets/fonts/CormorantGaramond.ttf'),
        ]) {
          final loader = FontLoader(family)..addFont(rootBundle.load(path));
          await loader.load();
        }
        for (final name in [
          size.width >= size.height
              ? 'intro-garden-wide.webp'
              : 'intro-garden-portrait.webp',
          'ha-mix.webp',
          'locket-ah-initials.webp',
          'intro-floral-hero-motion.webp',
          'intro-bellflower-closed.webp',
          'intro-floral-foliage.webp',
          'intro-floral-lower-motion.webp',
          'intro-upper-spray.webp',
          'intro-lower-sweep.webp',
          'reference-panel.webp',
          'botanical-arch-upper.webp',
          'botanical-arch-lower.webp',
          'reference-ribbon-left.webp',
          'reference-ribbon-right.webp',
          'reference-butterfly-olive.webp',
          'reference-butterfly-pink.webp',
          'calendar-illustration-v2.webp',
          'invitation-watercolor-paper.webp',
          'programme-wildflowers.webp',
          'programme-top-sprig.webp',
          'programme-bellflower.webp',
          'waze-app.jpg',
          'google-maps-app.jpg',
        ]) {
          final provider = AssetImage('$themeAssets/matcha/$name');
          final stream = provider.resolve(ImageConfiguration.empty);
          await precacheFlutterImage(stream);
        }
      });

      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: ArinahHafiyPage(),
          ),
        ),
      );
      await tester.runAsync(() async {
        // SVG parsing runs in the engine outside the fake test clock.
        await tester.pumpAndSettle();
      });
      await tester.pumpAndSettle();

      Future<void> capture(String page) async {
        if (output == null) return;
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final shot = await render.toImage();
          final png = (await shot.toByteData(format: ui.ImageByteFormat.png))!;
          await Directory(output).create(recursive: true);
          await File('$output/$page-$viewport.png').writeAsBytes(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          );
          shot.dispose();
        });
      }

      final open = find
          .byKey(const ValueKey('arinah-open-invitation'))
          .hitTestable();
      expect(open, findsOneWidget);
      const tabLabels = ['Kalendar', 'Jemputan', 'Lokasi'];
      for (final label in tabLabels) {
        expect(find.byTooltip(label).hitTestable(), findsNothing);
      }
      final button = tester.getRect(open);
      expect(button.left, greaterThanOrEqualTo(0));
      expect(button.top, greaterThanOrEqualTo(0));
      expect(button.right, lessThanOrEqualTo(size.width));
      expect(button.bottom, lessThanOrEqualTo(size.height));
      final monogram = find.byKey(const ValueKey('cover-monogram'));
      expect(monogram, findsOneWidget);
      final openingMonogram = tester.getRect(monogram);

      void expectMonogramRegistration() {
        final current = tester.getRect(monogram);
        expect(current.center.dx, closeTo(openingMonogram.center.dx, 1));
        expect(current.width, lessThanOrEqualTo(openingMonogram.width + 1));
        expect(
          current.width,
          greaterThanOrEqualTo(openingMonogram.width * .48),
        );
      }

      await capture('intro');
      await tester.tap(open);
      await tester.pump();
      final capturesIntro = [320, 390, 1440].contains(size.width);
      var introElapsed = 0;
      for (final (millisecond, phase) in [
        (560, 'intro-petals'),
        (1450, 'intro-handoff'),
        (2110, 'intro-wash'),
        (2690, 'intro-tabs'),
      ]) {
        await tester.pump(Duration(milliseconds: millisecond - introElapsed));
        introElapsed = millisecond;
        expectMonogramRegistration();
        for (final label in tabLabels) {
          expect(find.byTooltip(label).hitTestable(), findsNothing);
        }
        if (capturesIntro) await capture(phase);
      }
      // The controller reports completion on the first frame past 2800 ms.
      await tester.pump(Duration(milliseconds: 2817 - introElapsed));
      expectMonogramRegistration();
      for (final label in tabLabels) {
        expect(find.byTooltip(label).hitTestable(), findsOneWidget);
      }
      if (capturesIntro) await capture('intro-complete');
      await tester.pumpAndSettle();

      expect(find.text('Arinah & Hafiy'), findsOneWidget);
      final invitationTab = tester.getCenter(find.byTooltip('Jemputan')).dx;
      final programmeTab = tester.getCenter(find.byTooltip('Atur Cara')).dx;
      expect(invitationTab, lessThan(programmeTab));
      expect((invitationTab + programmeTab) / 2, closeTo(size.width / 2, 1));
      expect(tester.takeException(), isNull);
      if (size.width == 320) {
        await expectCoverClearance(tester);
      }

      await capture('cover');
      if (output != null) {
        await tester.ensureVisible(find.byTooltip('Lokasi'));
        await tester.pumpAndSettle();
        await capture('cover-tabs');
        await tester.tap(find.byTooltip('Lokasi'));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.text('Waze')).dy,
          tester.getCenter(find.text('Google Maps')).dy,
        );
        await capture('map-drawer');
        Navigator.of(tester.element(find.text('Pilih Aplikasi Peta'))).pop();
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.byTooltip('Kalendar'));
      await tester.tap(find.byTooltip('Kalendar'));
      await tester.pump();
      if (output != null && (size.width == 390 || size.width == 1440)) {
        var elapsed = 0;
        for (final frame in [288, 575, 821, 1019]) {
          await tester.pump(Duration(milliseconds: frame - elapsed));
          await capture('date-transition-$frame');
          elapsed = frame;
        }
      }
      await tester.pumpAndSettle();

      expect(find.text('Januari 2027'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('Impiana Hotel Senai, Johor'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(
        tester
            .getCenter(find.byKey(const ValueKey('arinah-add-to-calendar')))
            .dx,
        closeTo(size.width / 2, 1),
      );
      await capture('save-the-date');
      await tester.tap(find.byKey(const ValueKey('arinah-add-to-calendar')));
      await tester.pumpAndSettle();
      expect(find.text('Google Calendar'), findsOneWidget);
      expect(find.text('Apple Calendar'), findsOneWidget);
      await capture('calendar-popup');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Atur Cara'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 680));
      expect(find.text('Atur Cara Majlis').hitTestable(), findsOneWidget);
      expect(find.text('Majlis Tamat').hitTestable(), findsOneWidget);
      await capture('atur-cara');
      await Navigator.of(
        tester.element(find.text('Atur Cara Majlis')),
      ).maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Januari 2027').hitTestable(), findsOneWidget);
      expect(find.text('Atur Cara Majlis'), findsNothing);

      if (output != null) {
        await tester.tap(find.byTooltip('Lokasi'));
        await tester.pumpAndSettle();
        await capture('calendar-map-drawer');
        if (size.width == 390 || size.width == 1440) {
          Navigator.of(tester.element(find.text('Pilih Aplikasi Peta'))).pop();
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Jemputan'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 575));
          await capture('date-transition-return');
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Atur Cara'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 680));
          expect(find.text('Atur Cara Majlis').hitTestable(), findsOneWidget);
          await Navigator.of(
            tester.element(find.text('Atur Cara Majlis')),
          ).maybePop();
          await tester.pumpAndSettle();
          expect(find.text('Sarong Cincin').hitTestable(), findsOneWidget);
        }
      }
    });
  }
}

Future<void> expectCoverClearance(WidgetTester tester) async {
  final decor = find.byKey(const ValueKey('cover-decorations'));
  final origin = tester.getTopLeft(decor);
  final boundary = tester.renderObject<RenderRepaintBoundary>(decor);
  final (pixels, width, height) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return (data, image.width, image.height);
    } finally {
      image.dispose();
    }
  }))!;

  final content = {
    for (final label in [
      'MAJLIS',
      'Sarong Cincin',
      'Arinah & Hafiy',
      '23 . 01 . 2027',
    ])
      label: find.text(label),
    'AH monogram': find.byKey(const ValueKey('cover-monogram')),
  };
  for (final MapEntry(key: label, value: target) in content.entries) {
    final box = tester.getRect(target).shift(-origin);
    final search = box
        .inflate(16)
        .intersect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
    for (var y = search.top.floor(); y < search.bottom.ceil(); y++) {
      for (var x = search.left.floor(); x < search.right.ceil(); x++) {
        final dx =
            (box.left - x).clamp(0, double.infinity) +
            (x - box.right).clamp(0, double.infinity);
        final dy =
            (box.top - y).clamp(0, double.infinity) +
            (y - box.bottom).clamp(0, double.infinity);
        final alpha = pixels.getUint8((y * width + x) * 4 + 3);
        if (alpha >= 90 && dx * dx + dy * dy < 16 * 16) {
          fail('Cover art comes within 16px of "$label" at ($x, $y); $box');
        }
      }
    }
  }
}

Future<void> precacheFlutterImage(ImageStream stream) async {
  // Resolve the first image frame before capture so the export contains art.
  final ready = Completer<void>();
  final listener = ImageStreamListener(
    (frame, _) {
      frame.dispose();
      if (!ready.isCompleted) ready.complete();
    },
    onError: (error, stack) {
      if (!ready.isCompleted) ready.completeError(error, stack);
    },
  );
  stream.addListener(listener);
  try {
    await ready.future;
  } finally {
    stream.removeListener(listener);
  }
}
