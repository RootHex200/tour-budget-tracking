import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/tour_data.dart';
import '../theme/app_theme.dart';
import '../providers/providers.dart';
import 'avatar.dart';
import 'category_icon.dart';

class AddExpenseSheet extends ConsumerStatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  ConsumerState<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<AddExpenseSheet> {
  String _amount = '0';
  String _category = 'Food';
  String _whoId = 'ra';

  final List<String> _categories = ['Food', 'Transport', 'Stay', 'Activity', 'Other'];
  final List<String> _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'];

  void _press(String k) {
    setState(() {
      if (k == '⌫') {
        _amount = _amount.length <= 1 ? '0' : _amount.substring(0, _amount.length - 1);
      } else if (k == '.') {
        if (!_amount.contains('.')) _amount = '$_amount.';
      } else {
        _amount = _amount == '0' ? k : '$_amount$k';
      }
    });
  }

  double get _parsedAmount => double.tryParse(_amount) ?? 0;

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final formatter = NumberFormat('#,##,##0', 'en_IN');
    final perPerson = (_parsedAmount / kMembers.length).round();

    return Container(
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Grabber
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: p.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('New expense',
                  style: fraunces(size: 22, color: p.ink, letterSpacing: -0.5)),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel',
                    style: inter(size: 13, color: p.inkSoft, weight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Amount display
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '৳ ',
                  style: mono(
                    size: 26,
                    weight: FontWeight.w600,
                    color: p.ink.withValues(alpha: 0.45),
                  ),
                ),
                TextSpan(
                  text: formatter.format(_parsedAmount),
                  style: mono(
                    size: 54,
                    weight: FontWeight.w600,
                    color: p.ink,
                    letterSpacing: -2,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            '৳${formatter.format(perPerson)} per person · split ${kMembers.length} ways',
            style: mono(size: 11, weight: FontWeight.w500, color: p.inkMute, letterSpacing: 1),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),

          // Category chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) {
                final cat = _categories[i];
                final active = cat == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: active ? p.ink : p.card,
                      border: Border.all(color: active ? p.ink : p.line),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CategoryIcon(
                          category: cat,
                          color: active ? p.bg : p.ink,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat,
                          style: inter(
                            size: 12,
                            weight: FontWeight.w500,
                            color: active ? p.bg : p.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Paid by
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.card,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text('Paid by', style: inter(size: 12, color: p.inkSoft)),
                const Spacer(),
                Row(
                  children: kMembers.take(6).map((m) {
                    final active = m.id == _whoId;
                    return GestureDetector(
                      onTap: () => setState(() => _whoId = m.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(left: 4),
                        transformAlignment: Alignment.center,
                        transform: Matrix4.identity()..scale(active ? 1.1 : 1.0),
                        child: Opacity(
                          opacity: active ? 1.0 : 0.4,
                          child: MemberAvatar(member: m, size: 26, ring: active),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Number pad
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 2.4,
            children: _keys.map((k) {
              return GestureDetector(
                onTap: () => _press(k),
                child: Container(
                  decoration: BoxDecoration(
                    color: p.card,
                    border: Border.all(color: p.line),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      k,
                      style: mono(size: 20, weight: FontWeight.w500, color: p.ink),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),

          // Add button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _parsedAmount > 0
                  ? () {
                      ref.read(tourNotifierProvider.notifier).addExpense(
                            memberId: _whoId,
                            description: 'New ${_category.toLowerCase()} expense',
                            category: _category,
                            amount: _parsedAmount,
                          );
                      Navigator.of(context).pop();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                'Add ৳${formatter.format(_parsedAmount)} expense',
                style: inter(size: 15, weight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
