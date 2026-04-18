import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../models/member.dart';
import '../models/settlement.dart';
import '../widgets/avatar.dart';
import '../widgets/eyebrow.dart';
import '../widgets/amount_text.dart';

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(paletteProvider);
    final sorted = ref.watch(sortedMembersProvider);
    final settlements = ref.watch(settlementsProvider);
    final totalPaid = ref.watch(membersProvider).fold(0.0, (s, m) => s + m.paid);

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
                Eyebrow(text: 'Group · ${sorted.length} members', color: p.inkMute),
                const SizedBox(height: 4),
                Text('Balances', style: fraunces(size: 30, color: p.ink, letterSpacing: -1)),
                const SizedBox(height: 4),
                Text(
                  'Everyone sees the same number. No one has to ask.',
                  style: inter(size: 13, color: p.inkSoft),
                ),
              ],
            ),
          ),

          // Settlements hero card
          if (settlements.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              decoration: BoxDecoration(
                color: p.card,
                border: Border.all(color: p.primary, width: 1.5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  // Floating label
                  Align(
                    alignment: Alignment.topLeft,
                    child: Transform.translate(
                      offset: const Offset(0, -28),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'SETTLE IN ${settlements.length} TAPS',
                          style: mono(
                            size: 9,
                            weight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -12),
                    child: Column(
                      children: settlements.take(3).map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _SettleRow(settlement: s, palette: p),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),

          // Full member ledger
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Eyebrow(text: 'Full ledger', color: p.inkMute),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            decoration: BoxDecoration(
              color: p.card,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(18),
            ),
            clipBehavior: Clip.hardEdge,
            child: Column(
              children: sorted.asMap().entries.map((entry) {
                final i = entry.key;
                final m = entry.value;
                return _MemberRow(
                  member: m,
                  palette: p,
                  index: i,
                  totalPaid: totalPaid,
                  isLast: i == sorted.length - 1,
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 120),
        ],
      ),
    );
  }
}

class _SettleRow extends StatelessWidget {
  final Settlement settlement;
  final AppPalette palette;

  const _SettleRow({required this.settlement, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          MemberAvatar(member: settlement.from, size: 28),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_rounded, color: p.inkMute, size: 16),
          const SizedBox(width: 8),
          MemberAvatar(member: settlement.to, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: settlement.from.name,
                    style: inter(size: 12, weight: FontWeight.w600, color: p.ink),
                  ),
                  TextSpan(
                    text: ' → ${settlement.to.name}',
                    style: inter(size: 12, weight: FontWeight.w400, color: p.inkSoft),
                  ),
                ],
              ),
            ),
          ),
          AmountText(value: settlement.amount, size: 13, color: p.ink),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  final Member member;
  final AppPalette palette;
  final int index;
  final double totalPaid;
  final bool isLast;

  const _MemberRow({
    required this.member,
    required this.palette,
    required this.index,
    required this.totalPaid,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final formatter = NumberFormat('#,##,##0', 'en_IN');
    final delta = member.delta;
    final isCreditor = delta > 0;
    final isDebtor = delta < 0;
    final pct = totalPaid > 0 ? member.paid / totalPaid : 0.0;
    final deltaColor = isCreditor ? p.positive : isDebtor ? p.negative : p.inkSoft;
    final deltaLabel = isCreditor ? 'GETS BACK' : isDebtor ? 'OWES' : 'EVEN';

    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: p.line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        children: [
          Row(
            children: [
              MemberAvatar(member: member, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          member.name,
                          style: inter(size: 15, weight: FontWeight.w600, color: p.ink),
                        ),
                        const SizedBox(width: 8),
                        if (index == 0)
                          _Badge(label: 'TOP PAYER', bg: p.chip, color: p.ink),
                        if (member.paid == 0)
                          _Badge(
                            label: 'OWES ALL',
                            bg: p.negative.withValues(alpha: 0.1),
                            color: p.negative,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'paid ৳${formatter.format(member.paid)} · share ৳${formatter.format(member.share)}',
                      style: mono(size: 10, weight: FontWeight.w500, color: p.inkMute, letterSpacing: 0.3),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AmountText(
                    value: delta,
                    size: 15,
                    color: deltaColor,
                    showSign: true,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    deltaLabel,
                    style: mono(size: 9, weight: FontWeight.w600, color: p.inkMute, letterSpacing: 1),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Contribution bar
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Container(
              height: 4,
              color: p.line,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: pct.clamp(0.0, 1.0),
                  child: Container(color: member.tint),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color color;

  const _Badge({required this.label, required this.bg, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: mono(size: 9, weight: FontWeight.w600, color: color, letterSpacing: 0.8),
      ),
    );
  }
}
