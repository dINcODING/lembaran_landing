import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/whatsapp.dart';
import '../widgets/content.dart';
import '../widgets/invitation_preview.dart';
import '../widgets/site_shell.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initialSection});
  final String? initialSection;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final designKey = GlobalKey();
  final orderKey = GlobalKey();
  final faqKey = GlobalKey();
  final enquiryKey = GlobalKey();
  final supportingController = PageController(viewportFraction: .78);
  int supportingPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openInitialSection());
  }

  @override
  void dispose() {
    supportingController.dispose();
    super.dispose();
  }

  void _openInitialSection() {
    final target = switch (widget.initialSection) {
      'rekaan' => designKey.currentContext,
      'cara' => orderKey.currentContext,
      'soalan' => faqKey.currentContext,
      'hubungi' => enquiryKey.currentContext,
      _ => null,
    };
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      child: Column(
        children: [
          _hero(context),
          _InvitationCollection(key: designKey),
          const _PersonalisationStudio(),
          const _PracticalFeatures(),
          _Ordering(key: orderKey),
          _Faq(key: faqKey),
          _Enquiry(key: enquiryKey),
          const SiteFooter(),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 1000;
    return PageWidth(
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, mobile ? 42 : 48, 0, mobile ? 54 : 72),
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Text(
                    'Jemputan yang terasa seperti anda.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: mobile ? 39 : 62,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Rekaan digital khas untuk hari yang ingin dikenang.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, fontSize: 17),
                  ),
                ],
              ),
            ),
            SizedBox(height: mobile ? 32 : 36),
            if (mobile) _mobileHero() else _desktopHero(),
          ],
        ),
      ),
    );
  }

  Widget _desktopHero() {
    return SizedBox(
      height: 555,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.translate(
            offset: const Offset(0, 64),
            child: const InvitationCanvas(
              design: InvitationDesign.botanical,
              screen: InvitationScreen.schedule,
              height: 390,
            ),
          ),
          const SizedBox(width: 34),
          Column(
            children: [
              const InvitationCanvas(
                design: InvitationDesign.botanical,
                height: 480,
              ),
              const SizedBox(height: 8),
              QuietAction(
                label: 'Buka Jemputan',
                onPressed: () => Navigator.of(context).pushNamed('/preview'),
              ),
            ],
          ),
          const SizedBox(width: 34),
          Transform.translate(
            offset: const Offset(0, 28),
            child: const InvitationCanvas(
              design: InvitationDesign.botanical,
              screen: InvitationScreen.rsvp,
              height: 410,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileHero() {
    final supporting = [InvitationScreen.schedule, InvitationScreen.rsvp];
    return Column(
      children: [
        const InvitationCanvas(design: InvitationDesign.botanical, height: 470),
        const SizedBox(height: 8),
        QuietAction(
          label: 'Buka Jemputan',
          onPressed: () => Navigator.of(context).pushNamed('/preview'),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 390,
          child: PageView.builder(
            controller: supportingController,
            itemCount: supporting.length,
            onPageChanged: (value) => setState(() => supportingPage = value),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: InvitationCanvas(
                design: InvitationDesign.botanical,
                screen: supporting[index],
                height: 360,
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Paparan sebelumnya',
              onPressed: supportingPage == 0
                  ? null
                  : () => supportingController.previousPage(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                    ),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            Text(
              '${supportingPage + 1} / ${supporting.length}',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              tooltip: 'Paparan seterusnya',
              onPressed: supportingPage == supporting.length - 1
                  ? null
                  : () => supportingController.nextPage(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                    ),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class _InvitationCollection extends StatelessWidget {
  const _InvitationCollection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 78),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Cari gaya anda.',
                body:
                    'Satu jemputan boleh dibuka sebagai demo. Dua arah lain ialah konsep visual baharu.',
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 980
                      ? 3
                      : constraints.maxWidth >= 620
                      ? 2
                      : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 24) / columns;
                  return Wrap(
                    spacing: 24,
                    runSpacing: 42,
                    children: [
                      for (final design in InvitationDesign.values)
                        SizedBox(
                          width: width,
                          child: _CollectionItem(
                            design: design,
                            canvasHeight: math.min(width * 1.5, 560),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionItem extends StatelessWidget {
  const _CollectionItem({required this.design, required this.canvasHeight});
  final InvitationDesign design;
  final double canvasHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Center(
              child: InvitationCanvas(design: design, height: canvasHeight),
            ),
            if (!design.hasInteractiveDemo)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  color: AppColors.ink,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: const Text(
                    'Konsep',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 17),
        Text(
          design.name,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 4),
        Text(
          design.style,
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 18,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            QuietAction(
              label: design.hasInteractiveDemo ? 'Buka Demo' : 'Lihat Rekaan',
              onPressed: () => design.hasInteractiveDemo
                  ? Navigator.of(context).pushNamed('/preview')
                  : _showConcept(context, design),
            ),
            TextButton(
              onPressed: () => openWhatsApp(designName: design.name),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.mulberry,
                padding: const EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Saya Mahu Rekaan Ini',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showConcept(BuildContext context, InvitationDesign design) {
    final screen = MediaQuery.sizeOf(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${design.name} · Konsep',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                InvitationCanvas(
                  design: design,
                  height: math.min(screen.height - 190, 660),
                  shadow: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonalisationStudio extends StatefulWidget {
  const _PersonalisationStudio();

  @override
  State<_PersonalisationStudio> createState() => _PersonalisationStudioState();
}

class _PersonalisationStudioState extends State<_PersonalisationStudio> {
  Color accent = AppColors.mulberry;
  String font = 'Fraunces';
  String motif = 'Botani';

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 720;
    return PageWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 78),
        child: Column(
          children: [
            const SectionTitle(
              title: 'Direka untuk majlis anda.',
              body:
                  'Lihat bagaimana arah rekaan berubah. Penyesuaian sebenar dibuat oleh studio, bukan melalui editor layan diri.',
              center: true,
            ),
            const SizedBox(height: 32),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 16,
              children: [
                _ChoiceGroup(
                  label: 'Warna',
                  children: [
                    _ColorChoice(
                      color: AppColors.mulberry,
                      selected: accent == AppColors.mulberry,
                      onTap: () => setState(() => accent = AppColors.mulberry),
                    ),
                    _ColorChoice(
                      color: AppColors.vermilion,
                      selected: accent == AppColors.vermilion,
                      onTap: () => setState(() => accent = AppColors.vermilion),
                    ),
                    _ColorChoice(
                      color: AppColors.ink,
                      selected: accent == AppColors.ink,
                      onTap: () => setState(() => accent = AppColors.ink),
                    ),
                  ],
                ),
                _ChoiceGroup(
                  label: 'Tipografi',
                  children: [
                    _TextChoice(
                      label: 'Ekspresif',
                      selected: font == 'Fraunces',
                      onTap: () => setState(() => font = 'Fraunces'),
                    ),
                    _TextChoice(
                      label: 'Moden',
                      selected: font == 'Manrope',
                      onTap: () => setState(() => font = 'Manrope'),
                    ),
                  ],
                ),
                _ChoiceGroup(
                  label: 'Motif',
                  children: [
                    for (final value in ['Botani', 'Grafik', 'Formal'])
                      _TextChoice(
                        label: value,
                        selected: motif == value,
                        onTap: () => setState(() => motif = value),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              width: mobile ? double.infinity : 620,
              height: mobile ? 420 : 360,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
              ),
              child: CustomPaint(
                painter: _MotifPainter(accent: accent, motif: motif),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Nadia & Irfan',
                        style: TextStyle(
                          fontFamily: font,
                          color: accent,
                          fontSize: mobile ? 34 : 43,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '04 SEPTEMBER 2027',
                        style: TextStyle(
                          color: accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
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
    );
  }
}

class _ChoiceGroup extends StatelessWidget {
  const _ChoiceGroup({required this.label, required this.children});
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 2,
          runSpacing: 6,
          children: children,
        ),
      ],
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Pilih warna',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.ink : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

class _TextChoice extends StatelessWidget {
  const _TextChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.mulberry,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _MotifPainter extends CustomPainter {
  _MotifPainter({required this.accent, required this.motif});
  final Color accent;
  final String motif;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (motif == 'Grafik') {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(0, size.height * .2),
          radius: size.width * .28,
        ),
        -.5,
        3,
        false,
        paint,
      );
      canvas.drawCircle(
        Offset(size.width, size.height * .8),
        size.width * .24,
        paint,
      );
    } else if (motif == 'Formal') {
      final inset = Rect.fromLTWH(20, 20, size.width - 40, size.height - 40);
      canvas.drawRect(inset, paint);
      canvas.drawCircle(
        Offset(size.width / 2, 20),
        5,
        paint..style = PaintingStyle.fill,
      );
    } else {
      final fill = Paint()..color = accent.withValues(alpha: .88);
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(Offset(35 + i * 15, 45 + i * 7), 7 + i * .5, fill);
        canvas.drawCircle(
          Offset(size.width - 35 - i * 15, size.height - 45 - i * 7),
          7 + i * .5,
          fill,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MotifPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.motif != motif;
}

class _PracticalFeatures extends StatelessWidget {
  const _PracticalFeatures();

  static const features = [
    (
      InvitationScreen.rsvp,
      'Sahkan kehadiran',
      'Tetamu mengisi nama dan bilangan kehadiran terus dalam jemputan.',
    ),
    (
      InvitationScreen.location,
      'Cari lokasi',
      'Alamat dan tindakan membuka arah diletakkan bersama butiran majlis.',
    ),
    (
      InvitationScreen.schedule,
      'Semak atur cara',
      'Waktu penting dipaparkan ringkas supaya mudah dirujuk semula.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.border),
        ),
      ),
      child: PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 78),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Indah dibuka. Mudah digunakan.',
                body:
                    'Tiga perkara yang tetamu boleh lakukan tanpa mencari maklumat di tempat lain.',
              ),
              const SizedBox(height: 34),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 720 ? 1 : 3;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 22) / columns;
                  return Wrap(
                    spacing: 22,
                    runSpacing: 30,
                    children: [
                      for (final feature in features)
                        SizedBox(
                          width: width,
                          child: _FeatureDetail(feature: feature),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureDetail extends StatelessWidget {
  const _FeatureDetail({required this.feature});
  final (InvitationScreen, String, String) feature;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 285,
          width: double.infinity,
          color: feature.$1 == InvitationScreen.location
              ? AppColors.lilac
              : AppColors.pink,
          child: Center(
            child: ClipRect(
              child: InvitationCanvas(
                design: InvitationDesign.botanical,
                screen: feature.$1,
                height: 330,
                shadow: false,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          feature.$2,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 7),
        Text(
          feature.$3,
          style: const TextStyle(color: AppColors.muted, fontSize: 14),
        ),
      ],
    );
  }
}

class _Ordering extends StatelessWidget {
  const _Ordering({super.key});
  static const steps = [
    (
      '1',
      'Kongsi idea',
      'Ceritakan tarikh, suasana dan rujukan yang anda sukai.',
    ),
    (
      '2',
      'Semak rekaan',
      'Lihat arah visual dan kandungan yang disediakan untuk majlis anda.',
    ),
    (
      '3',
      'Terima pautan jemputan',
      'Selepas kandungan dipersetujui, pautan sedia untuk dikongsi.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 78),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              title: 'Bermula dengan idea anda.',
              body:
                  'Proses dipandu oleh studio dari perbualan pertama hingga pautan jemputan.',
            ),
            const SizedBox(height: 36),
            LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 700;
                return Flex(
                  direction: mobile ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < steps.length; i++) ...[
                      if (mobile)
                        _OrderStep(step: steps[i])
                      else
                        Expanded(child: _OrderStep(step: steps[i])),
                      if (i < steps.length - 1)
                        SizedBox(
                          width: mobile ? 0 : 28,
                          height: mobile ? 26 : 0,
                        ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderStep extends StatelessWidget {
  const _OrderStep({required this.step});
  final (String, String, String) step;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step.$1,
          style: const TextStyle(
            fontFamily: 'Fraunces',
            color: AppColors.mulberry,
            fontSize: 30,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.$2,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                step.$3,
                style: const TextStyle(color: AppColors.muted, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq({super.key});
  static const questions = [
    (
      'Apa yang boleh disesuaikan?',
      'Arah warna, tipografi, motif, kandungan pasangan, maklumat majlis dan pilihan muzik boleh dibincangkan mengikut konsep yang dipersetujui.',
    ),
    (
      'Apa yang perlu kami sediakan?',
      'Sediakan tarikh, lokasi, atur cara, nama pasangan, kandungan jemputan serta rujukan gaya atau warna yang anda sukai.',
    ),
    (
      'Bagaimana jemputan dikongsi?',
      'Anda menerima satu pautan yang boleh dibuka melalui pelayar telefon dan dikongsi dalam saluran pilihan anda.',
    ),
    (
      'Apa yang tetamu boleh lakukan?',
      'Tetamu boleh membaca butiran majlis, melihat atur cara, membuka arah lokasi, mengesahkan kehadiran dan menitipkan ucapan.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: PageWidth(
        maxWidth: 900,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 72),
          child: Column(
            children: [
              const SectionTitle(title: 'Soalan ringkas.', center: true),
              const SizedBox(height: 28),
              for (final question in questions)
                Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(vertical: 5),
                    childrenPadding: const EdgeInsets.fromLTRB(0, 0, 34, 18),
                    collapsedIconColor: AppColors.ink,
                    iconColor: AppColors.mulberry,
                    title: Text(
                      question.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          question.$2,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                          ),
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
}

class _Enquiry extends StatelessWidget {
  const _Enquiry({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 780;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jom cipta jemputan anda.',
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(fontSize: mobile ? 34 : 46),
        ),
        const SizedBox(height: 14),
        const Text(
          'Kongsi tarikh majlis dan gaya yang anda bayangkan.',
          style: TextStyle(color: AppColors.muted, fontSize: 16),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Bincang di WhatsApp',
          icon: Icons.arrow_outward_rounded,
          onPressed: () => openWhatsApp(),
        ),
      ],
    );

    final details = SizedBox(
      height: 320,
      child: Row(
        children: [
          Expanded(
            child: ClipRect(
              child: Image.asset(
                InvitationDesign.botanical.asset,
                height: 300,
                fit: BoxFit.cover,
                alignment: Alignment.topLeft,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRect(
              child: Image.asset(
                InvitationDesign.contemporary.asset,
                height: 250,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRect(
              child: Image.asset(
                InvitationDesign.evening.asset,
                height: 285,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
        ],
      ),
    );

    return PageWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 78),
        child: mobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [copy, const SizedBox(height: 34), details],
              )
            : Row(
                children: [
                  Expanded(flex: 4, child: copy),
                  const SizedBox(width: 72),
                  Expanded(flex: 6, child: details),
                ],
              ),
      ),
    );
  }
}
