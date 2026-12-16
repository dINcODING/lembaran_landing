import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/whatsapp.dart';

class SiteShell extends StatelessWidget {
  const SiteShell({super.key, required this.child, this.currentRoute = '/'});

  final Widget child;
  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SiteHeader(currentRoute: currentRoute),
            Expanded(child: SingleChildScrollView(primary: true, child: child)),
          ],
        ),
      ),
    );
  }
}

class SiteHeader extends StatelessWidget {
  const SiteHeader({super.key, required this.currentRoute});
  final String currentRoute;

  static const links = [
    ('Rekaan', 'rekaan'),
    ('Cara Tempahan', 'cara'),
    ('Soalan', 'soalan'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 960;
        return Container(
          height: compact ? 64 : 72,
          decoration: const BoxDecoration(
            color: AppColors.canvas,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 48),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () =>
                          Navigator.of(context).pushReplacementNamed('/'),
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Wordmark(),
                      ),
                    ),
                    const Spacer(),
                    if (!compact) ...[
                      for (final link in links)
                        TextButton(
                          onPressed: () => _openSection(context, link.$2),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 14,
                            ),
                          ),
                          child: Text(
                            link.$1,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const SizedBox(width: 10),
                      PrimaryButton(
                        label: 'Bincang Rekaan',
                        compact: true,
                        onPressed: () => openWhatsApp(),
                      ),
                    ] else
                      IconButton(
                        tooltip: 'Buka menu',
                        onPressed: () => _showMobileMenu(context),
                        icon: const Icon(Icons.menu_rounded),
                        color: AppColors.ink,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      showDragHandle: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final link in links)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: Text(
                  link.$1,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.arrow_forward_rounded, size: 19),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openSection(context, link.$2);
                },
              ),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Bincang Rekaan',
              onPressed: () {
                Navigator.of(sheetContext).pop();
                openWhatsApp();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openSection(BuildContext context, String section) {
    Navigator.of(context).pushReplacementNamed('/', arguments: section);
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.light = false});
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : AppColors.ink;
    return Semantics(
      label: 'Lembaran.my',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Lembaran',
            style: TextStyle(
              fontFamily: 'Fraunces',
              fontSize: 23,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.7,
              color: color,
            ),
          ),
          const SizedBox(width: 2),
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(top: 13),
            decoration: BoxDecoration(
              color: light ? AppColors.vermilion : AppColors.mulberry,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 2),
          Text(
            'my',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style =
        FilledButton.styleFrom(
          minimumSize: Size(0, compact ? 44 : 50),
          backgroundColor: AppColors.mulberry,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.muted,
          padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: TextStyle(
            fontFamily: 'Manrope',
            fontSize: compact ? 13 : 14,
            fontWeight: FontWeight.w800,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return Colors.black26;
            if (states.contains(WidgetState.hovered)) return Colors.white12;
            if (states.contains(WidgetState.focused)) {
              return AppColors.lilac.withValues(alpha: .28);
            }
            return null;
          }),
        );

    if (icon == null) {
      return FilledButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      iconAlignment: IconAlignment.end,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

class QuietAction extends StatelessWidget {
  const QuietAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_outward_rounded,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      iconAlignment: IconAlignment.end,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.mulberry,
          decorationThickness: 1.5,
        ),
      ),
    );
  }
}
