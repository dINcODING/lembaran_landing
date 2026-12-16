import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'site_shell.dart';

class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.maxWidth = 1240});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width < 600 ? 20 : 48),
          child: child,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.body,
    this.center = false,
    this.maxWidth = 720,
  });

  final String title;
  final String? body;
  final bool center;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return Align(
      alignment: center ? Alignment.center : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: center
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            Text(
              title,
              textAlign: center ? TextAlign.center : TextAlign.left,
              style: Theme.of(
                context,
              ).textTheme.displayMedium?.copyWith(fontSize: mobile ? 30 : 40),
            ),
            if (body != null) ...[
              const SizedBox(height: 12),
              Text(
                body!,
                textAlign: center ? TextAlign.center : TextAlign.left,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 16,
                  height: 1.55,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 800;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 26),
          child: mobile
              ? const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wordmark(),
                    SizedBox(height: 12),
                    Text(
                      'Jemputan digital khas untuk majlis anda.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                )
              : const Row(
                  children: [
                    Wordmark(),
                    Spacer(),
                    Text(
                      'Jemputan digital khas untuk majlis anda.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
