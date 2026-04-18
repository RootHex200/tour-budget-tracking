class TourTransaction {
  final String id;
  final String memberId;
  final String description;
  final String category;
  final double amount;
  final String timeLabel;
  final String dayGroup;

  const TourTransaction({
    required this.id,
    required this.memberId,
    required this.description,
    required this.category,
    required this.amount,
    required this.timeLabel,
    required this.dayGroup,
  });
}
