import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/tour_data.dart';
import '../models/member.dart';
import '../models/transaction.dart';
import '../models/settlement.dart';
import '../theme/app_theme.dart';

// ── Palette ──────────────────────────────────────────────────────────────────
final paletteProvider = StateProvider<AppPalette>((ref) => coralPalette);

// ── Members ───────────────────────────────────────────────────────────────────
final membersProvider = StateProvider<List<Member>>((ref) => List.from(kMembers));

// ── Transactions ──────────────────────────────────────────────────────────────
final transactionsProvider =
    StateProvider<List<TourTransaction>>((ref) => List.from(kTransactions));

// ── Active tab ────────────────────────────────────────────────────────────────
final activeTabProvider = StateProvider<int>((ref) => 0);

// ── Transaction filter category ───────────────────────────────────────────────
final txFilterProvider = StateProvider<String>((ref) => 'All');

// ── Computed: total spent ─────────────────────────────────────────────────────
final totalSpentProvider = Provider<double>((ref) {
  return ref.watch(transactionsProvider).fold(0, (s, t) => s + t.amount);
});

// ── Computed: remaining pool ──────────────────────────────────────────────────
final remainingProvider = Provider<double>((ref) {
  final spent = ref.watch(totalSpentProvider);
  return kTotalPool - spent;
});

// ── Computed: filtered transactions ──────────────────────────────────────────
final filteredTransactionsProvider = Provider<List<TourTransaction>>((ref) {
  final all = ref.watch(transactionsProvider);
  final filter = ref.watch(txFilterProvider);
  if (filter == 'All') return all;
  return all.where((t) => t.category == filter).toList();
});

// ── Computed: grouped transactions ────────────────────────────────────────────
final groupedTransactionsProvider =
    Provider<Map<String, List<TourTransaction>>>((ref) {
  final txs = ref.watch(filteredTransactionsProvider);
  final map = <String, List<TourTransaction>>{};
  for (final tx in txs) {
    (map[tx.dayGroup] ??= []).add(tx);
  }
  return map;
});

// ── Computed: sorted members ──────────────────────────────────────────────────
final sortedMembersProvider = Provider<List<Member>>((ref) {
  final members = ref.watch(membersProvider);
  return [...members]..sort((a, b) => b.paid.compareTo(a.paid));
});

// ── Computed: settlements ─────────────────────────────────────────────────────
final settlementsProvider = Provider<List<Settlement>>((ref) {
  final members = ref.watch(membersProvider);
  final creditors = members
      .where((m) => m.delta > 0)
      .toList()
    ..sort((a, b) => b.delta.compareTo(a.delta));
  final debtors = members
      .where((m) => m.delta < 0)
      .toList()
    ..sort((a, b) => a.delta.compareTo(b.delta));

  final creds = creditors.map((m) => _Bal(m, m.delta)).toList();
  final debs = debtors.map((m) => _Bal(m, -m.delta)).toList();

  final result = <Settlement>[];
  int ci = 0, di = 0;
  while (ci < creds.length && di < debs.length && result.length < 4) {
    final amt = creds[ci].left < debs[di].left ? creds[ci].left : debs[di].left;
    if (amt > 0.5) {
      result.add(Settlement(from: debs[di].member, to: creds[ci].member, amount: amt.roundToDouble()));
    }
    creds[ci].left -= amt;
    debs[di].left -= amt;
    if (creds[ci].left <= 0.5) ci++;
    if (debs[di].left <= 0.5) di++;
  }
  return result;
});

class _Bal {
  final Member member;
  double left;
  _Bal(this.member, this.left);
}

// ── Add expense action ────────────────────────────────────────────────────────
class TourNotifier extends Notifier<void> {
  @override
  void build() {}

  void addExpense({
    required String memberId,
    required String description,
    required String category,
    required double amount,
  }) {
    final tx = TourTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      memberId: memberId,
      description: description,
      category: category,
      amount: amount,
      timeLabel: 'Just now',
      dayGroup: 'Today',
    );
    ref.read(transactionsProvider.notifier).state = [
      tx,
      ...ref.read(transactionsProvider),
    ];
    // Update payer's paid amount
    final members = ref.read(membersProvider);
    ref.read(membersProvider.notifier).state = members.map((m) {
      if (m.id == memberId) return m.copyWith(paid: m.paid + amount);
      return m;
    }).toList();
  }
}

final tourNotifierProvider = NotifierProvider<TourNotifier, void>(TourNotifier.new);
