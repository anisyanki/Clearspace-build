import 'package:flutter/material.dart';
import '../src/l10n.dart';
import '../src/state.dart';
import '../src/theme.dart';

class Onboarding extends StatefulWidget {
  final AppState state;
  const Onboarding({super.key, required this.state});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final controller = PageController();
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final items = [
      (Icons.sd_storage_outlined, s.t('obTitle1'), s.t('obBody1')),
      (Icons.copy_all_outlined, s.t('obTitle2'), s.t('obBody2')),
      (Icons.verified_user_outlined, s.t('obTitle3'), s.t('obBody3')),
    ];
    final last = page == items.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(children: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.language_rounded, color: ClearspaceTheme.graphite),
                onSelected: (v) => widget.state.setLocaleCode(v),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'ar', child: Text('العربية')),
                  PopupMenuItem(value: 'fr', child: Text('Français')),
                  PopupMenuItem(value: 'en', child: Text('English')),
                  PopupMenuItem(value: '', child: Text('Auto')),
                ],
              ),
              const Spacer(),
              TextButton(
                onPressed: () => widget.state.setOnboarded(),
                child: Text(s.t('skip'),
                    style: ClearspaceTheme.text(context, s.t('skip'), color: ClearspaceTheme.graphiteSoft)),
              ),
            ]),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: items.length,
                onPageChanged: (i) => setState(() => page = i),
                itemBuilder: (context, i) {
                  final (icon, title, body) = items[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120, height: 120,
                          decoration: BoxDecoration(
                            color: ClearspaceTheme.teal.withValues(alpha: 0.22),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, size: 56, color: ClearspaceTheme.graphite),
                        ),
                        const SizedBox(height: 32),
                        Text(title,
                            textAlign: TextAlign.center,
                            style: ClearspaceTheme.text(context, title, size: 26, weight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        Text(body,
                            textAlign: TextAlign.center,
                            style: ClearspaceTheme.text(context, body, size: 16, color: ClearspaceTheme.graphiteSoft, height: 1.5)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(items.length, (i) {
                final on = i == page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  width: on ? 22 : 8, height: 8,
                  decoration: BoxDecoration(
                    color: on ? ClearspaceTheme.graphite : ClearspaceTheme.teal,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: ClearspaceTheme.graphite,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    if (last) {
                      widget.state.setOnboarded();
                    } else {
                      controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                    }
                  },
                  child: Text(last ? s.t('getStarted') : s.t('next'),
                      style: ClearspaceTheme.text(context, last ? s.t('getStarted') : s.t('next'),
                          size: 16, weight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
