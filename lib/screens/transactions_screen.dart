import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar.dart';
import '../widgets/eyebrow.dart';
import '../widgets/amount_text.dart';
import '../widgets/category_icon.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(paletteProvider);
    final members = ref.watch(membersProvider);
    final filter = ref.watch(txFilterProvider);
    final grouped = ref.watch(groupedTransactionsProvider);
    final filtered = ref.watch(filteredTransactionsProvider);
    final formatter = NumberFormat('#,##,##0', 'en_IN');

    final total = filtered.fold(0.0, (s, t) => s + t.amount);
    final avg = filtered.isNotEmpty ? (total / filtered.length).round() : 0;

    const cats = ['All', 'Food', 'Transport', 'Stay', 'Activity', 'Other'];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(
                  text: 'Ledger · ${ref.watch(transactionsProvider).length} entries',
                  color: p.inkMute,
                ),
                const SizedBox(height: 4),
                Text('Transactions',
                    style: fraunces(size: 30, color: p.ink, letterSpacing: -1)),
              ],
            ),
          ),

          // Summary band
          Container(
            margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL SPENT',
                          style: mono(
                            size: 9,
                            weight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.7),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: '৳',
                              style: mono(size: 14, weight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.55)),
                            ),
                            TextSpan(
                              text: formatter.format(total),
                              style: mono(size: 24, weight: FontWeight.w600, color: Colors.white, letterSpacing: -0.8),
                            ),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  VerticalDivider(color: Colors.white.withValues(alpha: 0.2), width: 1),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AVG / ENTRY',
                          style: mono(
                            size: 9,
                            weight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.7),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: '৳',
                              style: mono(size: 14, weight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.55)),
                            ),
                            TextSpan(
                              text: formatter.format(avg),
                              style: mono(size: 24, weight: FontWeight.w600, color: Colors.white, letterSpacing: -0.8),
                            ),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Category strip
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = cats[i];
                final active = cat == filter;
                return GestureDetector(
                  onTap: () => ref.read(txFilterProvider.notifier).state = cat,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? p.ink : Colors.transparent,
                      border: Border.all(color: active ? p.ink : p.line),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      cat,
                      style: inter(
                        size: 12,
                        weight: FontWeight.w500,
                        color: active ? p.bg : p.inkSoft,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Grouped transaction list
          ...grouped.entries.map((entry) {
            final dayTotal = entry.value.fold(0.0, (s, t) => s + t.amount);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    children: [
                      Eyebrow(text: entry.key, color: p.inkSoft),
                      const SizedBox(width: 10),
                      Expanded(child: Divider(color: p.line, height: 1)),
                      const SizedBox(width: 10),
                      Text(
                        '৳${formatter.format(dayTotal)}',
                        style: mono(size: 11, weight: FontWeight.w500, color: p.inkSoft),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: entry.value.map((tx) {
                      final member = members.firstWhere((m) => m.id == tx.memberId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.card,
                            border: Border.all(color: p.line),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: p.chip,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: CategoryIcon(
                                    category: tx.category,
                                    color: p.ink,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.description,
                                      style: inter(size: 14, weight: FontWeight.w500, color: p.ink),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        MemberAvatar(member: member, size: 18),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${member.name} paid · split ${members.length} ways',
                                          style: inter(size: 11, color: p.inkSoft),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  AmountText(value: tx.amount, size: 15, color: p.ink),
                                  const SizedBox(height: 3),
                                  Text(
                                    '৳${formatter.format((tx.amount / members.length).round())} / head',
                                    style: mono(size: 10, weight: FontWeight.w500, color: p.inkMute, letterSpacing: 0.5),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          }),

          const SizedBox(height: 120),
        ],
      ),
    );
  }
}
