import 'package:flutter/material.dart';

import '../core/app_theme.dart';

enum InvitationDesign { botanical, contemporary, evening }

extension InvitationDesignInfo on InvitationDesign {
  String get name => switch (this) {
    InvitationDesign.botanical => 'Mekar Berani',
    InvitationDesign.contemporary => 'Riang Moden',
    InvitationDesign.evening => 'Malam Perak',
  };

  String get style => switch (this) {
    InvitationDesign.botanical => 'Botani · romantik · berani',
    InvitationDesign.contemporary => 'Grafik · ceria · kontemporari',
    InvitationDesign.evening => 'Formal · dramatik · kemas',
  };

  String get asset => switch (this) {
    InvitationDesign.botanical => 'assets/images/invitation-botanical-v2.jpg',
    InvitationDesign.contemporary =>
      'assets/images/invitation-contemporary-v2.jpg',
    InvitationDesign.evening => 'assets/images/invitation-evening-v2.jpg',
  };

  String get names => switch (this) {
    InvitationDesign.botanical => 'Alya & Zikri',
    InvitationDesign.contemporary => 'Nadia & Irfan',
    InvitationDesign.evening => 'Sara & Haikal',
  };

  String get date => switch (this) {
    InvitationDesign.botanical => '18 JULAI 2027',
    InvitationDesign.contemporary => '04 SEPTEMBER 2027',
    InvitationDesign.evening => '20 NOVEMBER 2027',
  };

  bool get hasInteractiveDemo => this == InvitationDesign.botanical;
}

enum InvitationScreen { cover, schedule, rsvp, location, wishes }

extension InvitationScreenInfo on InvitationScreen {
  String get label => switch (this) {
    InvitationScreen.cover => 'Pembukaan',
    InvitationScreen.schedule => 'Atur cara',
    InvitationScreen.rsvp => 'Kehadiran',
    InvitationScreen.location => 'Lokasi',
    InvitationScreen.wishes => 'Ucapan',
  };

  IconData get icon => switch (this) {
    InvitationScreen.cover => Icons.auto_awesome_outlined,
    InvitationScreen.schedule => Icons.event_note_outlined,
    InvitationScreen.rsvp => Icons.how_to_reg_outlined,
    InvitationScreen.location => Icons.near_me_outlined,
    InvitationScreen.wishes => Icons.favorite_border_rounded,
  };
}

class InvitationCanvas extends StatelessWidget {
  const InvitationCanvas({
    super.key,
    required this.design,
    this.screen = InvitationScreen.cover,
    this.height = 520,
    this.shadow = true,
  });

  final InvitationDesign design;
  final InvitationScreen screen;
  final double height;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label:
          '${design.name}, kandungan demo, paparan ${screen.label.toLowerCase()}',
      child: Container(
        width: height * 2 / 3,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          boxShadow: shadow
              ? const [
                  BoxShadow(
                    color: Color(0x160D0910),
                    blurRadius: 24,
                    offset: Offset(0, 12),
                  ),
                ]
              : null,
        ),
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                design.asset,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
              Padding(
                padding: EdgeInsets.all(height * .075),
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  child: _InvitationContent(
                    key: ValueKey(screen),
                    design: design,
                    screen: screen,
                    scale: height / 520,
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

class _InvitationContent extends StatelessWidget {
  const _InvitationContent({
    super.key,
    required this.design,
    required this.screen,
    required this.scale,
  });

  final InvitationDesign design;
  final InvitationScreen screen;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return switch (screen) {
      InvitationScreen.cover => _cover(context),
      InvitationScreen.schedule => _panel(
        context,
        title: 'Atur cara',
        icon: Icons.event_note_outlined,
        child: const Column(
          children: [
            _ScheduleRow(time: '11.00', text: 'Ketibaan tetamu'),
            _ScheduleRow(time: '12.30', text: 'Majlis bersanding'),
            _ScheduleRow(time: '4.00', text: 'Majlis selesai'),
          ],
        ),
      ),
      InvitationScreen.rsvp => _panel(
        context,
        title: 'Sahkan kehadiran',
        icon: Icons.how_to_reg_outlined,
        child: const Column(
          children: [
            _DemoField(label: 'Nama tetamu'),
            SizedBox(height: 8),
            _DemoField(label: 'Bilangan tetamu'),
            SizedBox(height: 12),
            _DemoActionLabel(label: 'Contoh tindakan: Hantar RSVP'),
          ],
        ),
      ),
      InvitationScreen.location => _panel(
        context,
        title: 'Lokasi majlis',
        icon: Icons.near_me_outlined,
        child: const Column(
          children: [
            Text(
              'Ruang Acara',
              style: TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 21,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Butiran alamat contoh',
              style: TextStyle(color: AppColors.muted, fontSize: 10),
            ),
            SizedBox(height: 14),
            _DemoActionLabel(label: 'Contoh tindakan: Buka arah'),
          ],
        ),
      ),
      InvitationScreen.wishes => _panel(
        context,
        title: 'Titipkan ucapan',
        icon: Icons.favorite_border_rounded,
        child: const Column(
          children: [
            _DemoField(label: 'Nama'),
            SizedBox(height: 8),
            _DemoField(label: 'Ucapan anda', tall: true),
            SizedBox(height: 12),
            _DemoActionLabel(label: 'Contoh tindakan: Kirim ucapan'),
          ],
        ),
      ),
    };
  }

  Widget _cover(BuildContext context) {
    final color = design == InvitationDesign.botanical
        ? AppColors.mulberry
        : AppColors.ink;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          color: Colors.white.withValues(alpha: .88),
          child: const Text(
            'KANDUNGAN DEMO',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),
        SizedBox(height: 17 * scale),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 14 * scale,
            vertical: 10 * scale,
          ),
          color: Colors.white.withValues(alpha: .84),
          child: Text(
            design.names,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: design == InvitationDesign.contemporary
                  ? 'Manrope'
                  : 'Fraunces',
              fontSize: 31 * scale,
              fontWeight: design == InvitationDesign.contemporary
                  ? FontWeight.w800
                  : FontWeight.w600,
              letterSpacing: -1,
              color: color,
            ),
          ),
        ),
        SizedBox(height: 12 * scale),
        Text(
          design.date,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 8.5 * scale,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _panel(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(17 * scale),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .94),
          border: Border.all(color: AppColors.border),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 220,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.mulberry, size: 21),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(fontSize: 23),
                ),
                const SizedBox(height: 17),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.time, required this.text});
  final String time;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              time,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppColors.vermilion,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 10))),
        ],
      ),
    );
  }
}

class _DemoField extends StatelessWidget {
  const _DemoField({required this.label, this.tall = false});
  final String label;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: tall ? 47 : 33,
      alignment: Alignment.topLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 9, color: AppColors.muted),
      ),
    );
  }
}

class _DemoActionLabel extends StatelessWidget {
  const _DemoActionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.pink,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.mulberry),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.mulberry,
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
