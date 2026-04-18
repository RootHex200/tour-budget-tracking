import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';
import 'eyebrow.dart';

class TransparencyBar extends StatelessWidget {
  final List<Member> members;
  final AppPalette palette;

  const TransparencyBar({
    super.key,
    required this.members,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final totalPaid = members.fold(0.0, (s, m) => s + m.paid);
    final formatter = NumberFormat('#,##,##0', 'en_IN');
    final topPayer = members.reduce((a, b) => a.paid > b.paid ? a : b);
    final noPayer = members.where((m) => m.paid == 0).firstOrNull;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Eyebrow(text: "Who's fronted what", color: p.inkMute),
              Text(
                '৳${formatter.format(totalPaid)} paid',
                style: mono(size: 11, weight: FontWeight.w500, color: p.inkSoft),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 42,
              child: Row(
                children: members.map((m) {
                  final w = totalPaid > 0 ? m.paid / totalPaid : 0.0;
                  return Expanded(
                    flex: (w * 1000).toInt().clamp(5, 1000),
                    child: Container(
                      decoration: BoxDecoration(
                        color: m.tint,
                      ),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 4),
                          child: Text(
                            m.initials,
                            style: mono(
                              size: 9,
                              weight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'paid most · ${topPayer.name}',
                style: mono(size: 10, weight: FontWeight.w500, color: p.inkMute),
              ),
              if (noPayer != null)
                Text(
                  "hasn't paid yet · ${noPayer.name}",
                  style: mono(size: 10, weight: FontWeight.w500, color: p.inkMute),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
