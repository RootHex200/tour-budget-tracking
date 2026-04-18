import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/providers.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const ProviderScope(child: BudgetTourApp()));
}

class BudgetTourApp extends ConsumerWidget {
  const BudgetTourApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(paletteProvider);
    return MaterialApp(
      title: 'Tour Budget',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(palette),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(paletteProvider);

    return Scaffold(
      backgroundColor: p.bg,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(44),
        child: _AppBar(palette: p),
      ),
      body: const MainShell(),
    );
  }
}

class _AppBar extends ConsumerWidget {
  final AppPalette palette;
  const _AppBar({required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    return AppBar(
      backgroundColor: p.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 20,
      title: Text(
        'BUDGET TOUR',
        style: mono(
          size: 11,
          weight: FontWeight.w700,
          color: p.inkMute,
          letterSpacing: 2.5,
        ),
      ),
      actions: [
        _PaletteButton(palette: p),
        const SizedBox(width: 12),
      ],
    );
  }
}

class _PaletteButton extends ConsumerWidget {
  final AppPalette palette;
  const _PaletteButton({required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (_) => _PaletteSheet(palette: p),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(10),
          color: p.card,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...kPalettes.map((pal) => Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pal.primary,
                  ),
                )),
            Text(
              'Tweaks',
              style: inter(size: 11, weight: FontWeight.w500, color: p.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteSheet extends ConsumerWidget {
  final AppPalette palette;
  const _PaletteSheet({required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final current = ref.watch(paletteProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 40,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PALETTE · TWEAKS',
            style: mono(size: 10, weight: FontWeight.w700, color: p.inkMute, letterSpacing: 1.5),
          ),
          const SizedBox(height: 14),
          ...kPalettes.map((pal) {
            final selected = pal.key == current.key;
            return GestureDetector(
              onTap: () {
                ref.read(paletteProvider.notifier).state = pal;
                Navigator.of(context).pop();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: selected ? Colors.black87 : const Color(0xFFEEE5D0),
                    width: selected ? 1.5 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Row(
                      children: [
                        _Swatch(pal.bg),
                        _Swatch(pal.primary),
                        _Swatch(pal.accent),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Text(
                      pal.name,
                      style: inter(
                          size: 13,
                          weight: FontWeight.w600,
                          color: const Color(0xFF1A1613)),
                    ),
                    const Spacer(),
                    if (selected)
                      const Icon(Icons.check_rounded,
                          size: 16, color: Colors.black87),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  const _Swatch(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 24,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
    );
  }
}
