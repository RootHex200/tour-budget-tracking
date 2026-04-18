import 'member.dart';

class Settlement {
  final Member from;
  final Member to;
  final double amount;

  const Settlement({required this.from, required this.to, required this.amount});
}
