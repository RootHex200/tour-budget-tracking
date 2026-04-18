import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/add_expense_sheet.dart';
import 'home_screen.dart';
import 'transactions_screen.dart';
import 'members_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(paletteProvider);
    final tab = ref.watch(activeTabProvider);
    final bottom = MediaQuery.of(context).padding.bottom;
    final navHeight = 80.0 + (bottom > 0 ? bottom : 16);

    return Stack(
      children: [
        // Screen content — scrolls behind the tab bar
        Positioned.fill(
          child: IndexedStack(
            index: tab,
            children: [
              HomeScreen(
                onGotoTx: () => ref.read(activeTabProvider.notifier).state = 1,
                onGotoMembers: () => ref.read(activeTabProvider.notifier).state = 2,
              ),
              const TransactionsScreen(),
              const MembersScreen(),
            ],
          ),
        ),

        // Tab bar — anchored to bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: navHeight,
          child: _TabBar(palette: p),
        ),

        // Floating + button — lives in the outer Stack so it's always hittable
        Positioned(
          right: 22,
          bottom: navHeight - 4,
          child: _FabButton(palette: p),
        ),
      ],
    );
  }
}

// ── Tab bar ───────────────────────────────────────────────────────────────────

class _TabBar extends ConsumerWidget {
  final AppPalette palette;
  const _TabBar({required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final tab = ref.watch(activeTabProvider);
    final bottom = MediaQuery.of(context).padding.bottom;

    const tabs = [
      _TabItem(id: 0, label: 'Pool',     icon: Icons.blur_circular_outlined,  activeIcon: Icons.blur_circular_rounded),
      _TabItem(id: 1, label: 'Ledger',   icon: Icons.receipt_long_outlined,    activeIcon: Icons.receipt_long_rounded),
      _TabItem(id: 2, label: 'Balances', icon: Icons.group_outlined,           activeIcon: Icons.group_rounded),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: p.card,
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: tabs.map((t) {
            final active = tab == t.id;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(activeTabProvider.notifier).state = t.id,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: active ? p.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? t.activeIcon : t.icon,
                        color: active ? p.bg : p.inkSoft,
                        size: 20,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        t.label.toUpperCase(),
                        style: mono(
                          size: 9,
                          weight: FontWeight.w600,
                          color: active ? p.bg : p.inkSoft,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── FAB ───────────────────────────────────────────────────────────────────────

class _FabButton extends StatelessWidget {
  final AppPalette palette;
  const _FabButton({required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddExpenseSheet(),
        );
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.primary,
          boxShadow: [
            BoxShadow(
              color: p.primary.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}

// ── Tab item data ─────────────────────────────────────────────────────────────

class _TabItem {
  final int id;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _TabItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
