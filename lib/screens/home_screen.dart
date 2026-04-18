import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/tour_data.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/breathing_pool.dart';
import '../widgets/transparency_bar.dart';
import '../widgets/avatar.dart';
import '../widgets/eyebrow.dart';
import '../widgets/amount_text.dart';
import '../widgets/category_icon.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onGotoTx;
  final VoidCallback onGotoMembers;

  const HomeScreen({
    super.key,
    required this.onGotoTx,
    required this.onGotoMembers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(paletteProvider);
    final members = ref.watch(membersProvider);
    final spent = ref.watch(totalSpentProvider);
    ref.watch(remainingProvider);
    final sortedMembers = ref.watch(sortedMembersProvider);
    final transactions = ref.watch(transactionsProvider);
    final formatter = NumberFormat('#,##,##0', 'en_IN');

    final biggestPayer = sortedMembers.first;
    final recent = transactions.take(2).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        text: 'Tour · Day $kDayNumber of $kTotalDays',
                        color: p.inkMute,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        kTourName,
                        style: fraunces(size: 30, color: p.ink, letterSpacing: -1),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        kTourSubtitle,
                        style: inter(size: 13, color: p.inkSoft),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AvatarStack(members: members, size: 28, max: 4),
              ],
            ),
          ),

          // Breathing Pool
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BreathingPool(
                pool: kTotalPool,
                spent: spent,
                palette: p,
              ),
            ),
          ),

          // Stats row
          Container(
            margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: p.card,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(16),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat(label: 'Spent', value: formatter.format(spent), unit: '৳', palette: p),
                  VerticalDivider(color: p.line, width: 1),
                  _Stat(label: 'Per head', value: formatter.format(kPerHead), unit: '৳', palette: p),
                  VerticalDivider(color: p.line, width: 1),
                  _Stat(label: 'Days left', value: '${kTotalDays - kDayNumber}', palette: p),
                ],
              ),
            ),
          ),

          // Transparency bar
          const SizedBox(height: 22),
          TransparencyBar(members: sortedMembers, palette: p),

          // Recent activity
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Eyebrow(text: 'Just now', color: p.inkMute),
                    GestureDetector(
                      onTap: onGotoTx,
                      child: Text(
                        'See all →',
                        style: inter(
                          size: 11,
                          weight: FontWeight.w600,
                          color: p.primary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...recent.map((tx) {
                  final member = members.firstWhere((m) => m.id == tx.memberId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.card,
                        border: Border.all(color: p.line),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          MemberAvatar(member: member, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${member.name} · ',
                                        style: inter(size: 13, weight: FontWeight.w500, color: p.inkSoft),
                                      ),
                                      TextSpan(
                                        text: tx.description,
                                        style: inter(size: 13, weight: FontWeight.w500, color: p.ink),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    CategoryIcon(category: tx.category, color: p.inkMute, size: 11),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${tx.category.toUpperCase()} · ${tx.timeLabel}',
                                      style: mono(size: 10, weight: FontWeight.w500, color: p.inkMute, letterSpacing: 0.5),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          AmountText(value: tx.amount, size: 14, color: p.ink),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Biggest payer trust card
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: GestureDetector(
              onTap: onGotoMembers,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.accent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    MemberAvatar(member: biggestPayer, size: 40, ring: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GROUP IS OWED BACK',
                            style: mono(
                              size: 9,
                              weight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.7),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${biggestPayer.name} fronted the most',
                            style: fraunces(size: 17, color: Colors.white, letterSpacing: -0.3),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AmountText(
                          value: biggestPayer.delta,
                          size: 15,
                          color: Colors.white,
                          showSign: true,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'BALANCE',
                          style: mono(
                            size: 9,
                            weight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.7),
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 120),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final AppPalette palette;

  const _Stat({
    required this.label,
    required this.value,
    this.unit,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: mono(size: 9, weight: FontWeight.w600, color: p.inkMute, letterSpacing: 1.5),
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  if (unit != null)
                    TextSpan(
                      text: '$unit ',
                      style: mono(size: 12, weight: FontWeight.w500, color: p.ink.withValues(alpha: 0.55)),
                    ),
                  TextSpan(
                    text: value,
                    style: mono(size: 20, weight: FontWeight.w600, color: p.ink, letterSpacing: -0.5),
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
