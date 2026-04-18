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

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          // Status bar color match
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).padding.top,
            child: Container(color: p.bg),
          ),

          // Screen content
          Positioned.fill(
            child: SafeArea(
              bottom: false,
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
          ),

          // Always-visible tab bar + FAB
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomNav(palette: p),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends ConsumerWidget {
  final AppPalette palette;
  const _BottomNav({required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final tab = ref.watch(activeTabProvider);
    final bottom = MediaQuery.of(context).padding.bottom;

    final tabs = [
      _TabItem(
        id: 0,
        label: 'Pool',
        icon: Icons.blur_circular_rounded,
        activeIcon: Icons.blur_circular_rounded,
      ),
      _TabItem(
        id: 1,
        label: 'Ledger',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
      ),
      _TabItem(
        id: 2,
        label: 'Balances',
        icon: Icons.group_outlined,
        activeIcon: Icons.group_rounded,
      ),
    ];

    return Container(
      padding: EdgeInsets.only(bottom: bottom > 0 ? bottom : 16),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topRight,
        children: [
          // Tab bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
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
          ),

          // Floating + button
          Positioned(
            right: 22,
            top: -68,
            child: GestureDetector(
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
            ),
          ),
        ],
      ),
    );
  }
}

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
