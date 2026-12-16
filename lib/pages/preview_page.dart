import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/whatsapp.dart';
import '../widgets/content.dart';
import '../widgets/invitation_preview.dart';
import '../widgets/site_shell.dart';

class PreviewPage extends StatefulWidget {
  const PreviewPage({super.key});

  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  InvitationScreen screen = InvitationScreen.cover;
  bool opened = false;

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 800;
    final invitation = InvitationCanvas(
      design: InvitationDesign.botanical,
      screen: screen,
      height: mobile ? 510 : 650,
    );
    final controls = _DemoControls(
      opened: opened,
      screen: screen,
      onOpen: () => setState(() {
        opened = true;
        screen = InvitationScreen.schedule;
      }),
      onSelected: (value) => setState(() {
        opened = true;
        screen = value;
      }),
      onFullscreen: _showFullscreen,
    );

    return SiteShell(
      currentRoute: '/preview',
      child: Column(
        children: [
          PageWidth(
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, mobile ? 30 : 42, 0, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QuietAction(
                    label: 'Kembali ke koleksi',
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.of(
                      context,
                    ).pushReplacementNamed('/', arguments: 'rekaan'),
                  ),
                  const SizedBox(height: 10),
                  const SectionTitle(
                    title: 'Buka sesuatu yang indah.',
                    body:
                        'Demo ini menggunakan kandungan contoh. Pilih bahagian jemputan untuk melihat alirannya.',
                    maxWidth: 680,
                  ),
                ],
              ),
            ),
          ),
          PageWidth(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: mobile ? 30 : 46),
              child: mobile
                  ? Column(
                      children: [
                        invitation,
                        const SizedBox(height: 26),
                        controls,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 6, child: Center(child: invitation)),
                        const SizedBox(width: 72),
                        Expanded(flex: 4, child: controls),
                      ],
                    ),
            ),
          ),
          _DemoEnquiry(),
          const SiteFooter(),
        ],
      ),
    );
  }

  void _showFullscreen() {
    showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (context) => const _FullscreenDemo(),
    );
  }
}

class _DemoControls extends StatelessWidget {
  const _DemoControls({
    required this.opened,
    required this.screen,
    required this.onOpen,
    required this.onSelected,
    required this.onFullscreen,
  });

  final bool opened;
  final InvitationScreen screen;
  final VoidCallback onOpen;
  final ValueChanged<InvitationScreen> onSelected;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          opened ? screen.label : 'Alya & Zikri',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 9),
        Text(
          opened
              ? 'Gunakan pilihan di bawah untuk bergerak antara bahagian jemputan.'
              : 'Mulakan seperti tetamu yang baru menerima pautan jemputan.',
          style: const TextStyle(color: AppColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 22),
        if (!opened)
          PrimaryButton(
            label: 'Buka Jemputan',
            icon: Icons.arrow_forward_rounded,
            onPressed: onOpen,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in InvitationScreen.values)
                ChoiceChip(
                  avatar: Icon(
                    item.icon,
                    size: 16,
                    color: screen == item ? Colors.white : AppColors.mulberry,
                  ),
                  label: Text(item.label),
                  selected: screen == item,
                  onSelected: (_) => onSelected(item),
                  selectedColor: AppColors.mulberry,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelStyle: TextStyle(
                    color: screen == item ? Colors.white : AppColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        const SizedBox(height: 18),
        QuietAction(
          label: 'Buka skrin penuh',
          icon: Icons.open_in_full_rounded,
          onPressed: onFullscreen,
        ),
        const SizedBox(height: 20),
        const Text(
          'Nama, tarikh dan lokasi dalam demo ini ialah kandungan contoh. Tiada maklumat dihantar apabila anda menukar paparan.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _FullscreenDemo extends StatefulWidget {
  const _FullscreenDemo();

  @override
  State<_FullscreenDemo> createState() => _FullscreenDemoState();
}

class _FullscreenDemoState extends State<_FullscreenDemo> {
  InvitationScreen screen = InvitationScreen.cover;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final canvasHeight = math.min(size.height - 155, 720.0);
    final index = InvitationScreen.values.indexOf(screen);
    return Dialog.fullscreen(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Expanded(child: Wordmark()),
                  Text(
                    screen.label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Tutup demo',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: InvitationCanvas(
                  design: InvitationDesign.botanical,
                  screen: screen,
                  height: canvasHeight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: index == 0
                        ? null
                        : () => setState(
                            () => screen = InvitationScreen.values[index - 1],
                          ),
                    child: const Text('Sebelum'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: index == InvitationScreen.values.length - 1
                        ? null
                        : () => setState(
                            () => screen = InvitationScreen.values[index + 1],
                          ),
                    child: const Text('Seterusnya'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoEnquiry extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.border),
        ),
      ),
      child: PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Wrap(
            spacing: 32,
            runSpacing: 22,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(
                  'Mahukan rekaan yang dibentuk untuk majlis anda?',
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 36),
                ),
              ),
              PrimaryButton(
                label: 'Bincang di WhatsApp',
                icon: Icons.arrow_outward_rounded,
                onPressed: () => openWhatsApp(designName: 'Mekar Berani'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
