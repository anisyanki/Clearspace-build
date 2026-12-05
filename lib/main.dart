import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'src/l10n.dart';
import 'src/state.dart';
import 'src/theme.dart';
import 'ui/onboarding.dart';
import 'ui/home_page.dart';
import 'ui/review_page.dart';
import 'ui/history_page.dart';
import 'ui/settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ClearspaceApp());
}

class ClearspaceApp extends StatefulWidget {
  const ClearspaceApp({super.key});
  @override
  State<ClearspaceApp> createState() => _ClearspaceAppState();
}

class _ClearspaceAppState extends State<ClearspaceApp> {
  final AppState state = AppState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final locale = state.localeCode.isEmpty ? null : Locale(state.localeCode);
        return MaterialApp(
          title: 'Clearspace',
          debugShowCheckedModeBanner: false,
          theme: ClearspaceTheme.light(),
          locale: locale,
          supportedLocales: L10n.supported,
          localizationsDelegates: [
            L10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: !state.loaded
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : state.onboarded
                  ? Shell(state: state)
                  : Onboarding(state: state),
        );
      },
    );
  }
}

class Shell extends StatefulWidget {
  final AppState state;
  const Shell({super.key, required this.state});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final pages = [
      HomePage(state: widget.state),
      ReviewPage(state: widget.state),
      HistoryPage(state: widget.state),
      SettingsPage(state: widget.state),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.sd_storage_outlined), label: s.t('tabHome')),
          BottomNavigationBarItem(icon: const Icon(Icons.cleaning_services_outlined), label: s.t('tabReview')),
          BottomNavigationBarItem(icon: const Icon(Icons.history_rounded), label: s.t('tabHistory')),
          BottomNavigationBarItem(icon: const Icon(Icons.settings_outlined), label: s.t('tabSettings')),
        ],
      ),
    );
  }
}
