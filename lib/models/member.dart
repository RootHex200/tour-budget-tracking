import 'package:flutter/material.dart';

class Member {
  final String id;
  final String name;
  final String initials;
  final double paid;
  final double share;
  final Color tint;

  const Member({
    required this.id,
    required this.name,
    required this.initials,
    required this.paid,
    required this.share,
    required this.tint,
  });

  double get delta => paid - share;
  bool get isCreditor => delta > 0;
  bool get isDebtor => delta < 0;

  Member copyWith({double? paid}) => Member(
        id: id,
        name: name,
        initials: initials,
        paid: paid ?? this.paid,
        share: share,
        tint: tint,
      );
}
