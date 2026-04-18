import 'package:flutter/material.dart';
import '../models/member.dart';
import '../models/transaction.dart';

const double kTotalPool = 64000;
const double kTotalSpent = 41280;
const double kPerHead = 8000;
const String kTourName = "Cox's Bazar Loop";
const String kTourSubtitle = '8 friends · 5 days · Apr 22–26';
const int kDayNumber = 3;
const int kTotalDays = 5;

final List<Member> kMembers = [
  const Member(id: 'ra', name: 'Rafiq',   initials: 'RA', paid: 12400, share: 5160, tint: Color(0xFFF4A261)),
  const Member(id: 'sa', name: 'Samira',  initials: 'SA', paid: 9200,  share: 5160, tint: Color(0xFF2A9D8F)),
  const Member(id: 'ta', name: 'Tanvir',  initials: 'TA', paid: 6800,  share: 5160, tint: Color(0xFFE76F51)),
  const Member(id: 'na', name: 'Nadia',   initials: 'NA', paid: 5400,  share: 5160, tint: Color(0xFF8D6A9F)),
  const Member(id: 'im', name: 'Imran',   initials: 'IM', paid: 3680,  share: 5160, tint: Color(0xFFD7B377)),
  const Member(id: 'fa', name: 'Farhana', initials: 'FA', paid: 2200,  share: 5160, tint: Color(0xFF4A7C74)),
  const Member(id: 'sh', name: 'Shuvo',   initials: 'SH', paid: 1600,  share: 5160, tint: Color(0xFFC06B4F)),
  const Member(id: 'ru', name: 'Rumi',    initials: 'RU', paid: 0,     share: 5160, tint: Color(0xFF6E8B7A)),
];

final List<TourTransaction> kTransactions = [
  const TourTransaction(id: 't1',  memberId: 'ra', description: 'Petrol — Dhaka to Chittagong', category: 'Transport', amount: 4800,  timeLabel: '2h ago',      dayGroup: 'Today'),
  const TourTransaction(id: 't2',  memberId: 'sa', description: 'Seafood dinner at Jhau Bon',   category: 'Food',      amount: 3640,  timeLabel: '4h ago',      dayGroup: 'Today'),
  const TourTransaction(id: 't3',  memberId: 'ta', description: 'Sugandha Beach parking',       category: 'Transport', amount: 200,   timeLabel: '6h ago',      dayGroup: 'Today'),
  const TourTransaction(id: 't4',  memberId: 'na', description: 'Coconuts & snacks',            category: 'Food',      amount: 480,   timeLabel: '8h ago',      dayGroup: 'Today'),
  const TourTransaction(id: 't5',  memberId: 'ra', description: 'Hotel Sea Palace — 2 nights',  category: 'Stay',      amount: 12800, timeLabel: 'Yesterday',   dayGroup: 'Yesterday'),
  const TourTransaction(id: 't6',  memberId: 'sa', description: 'Himchari day trip — boat',     category: 'Activity',  amount: 3200,  timeLabel: 'Yesterday',   dayGroup: 'Yesterday'),
  const TourTransaction(id: 't7',  memberId: 'im', description: 'Breakfast — Poushee',          category: 'Food',      amount: 1640,  timeLabel: 'Yesterday',   dayGroup: 'Yesterday'),
  const TourTransaction(id: 't8',  memberId: 'ta', description: 'Toll & road snacks',           category: 'Transport', amount: 720,   timeLabel: 'Yesterday',   dayGroup: 'Yesterday'),
  const TourTransaction(id: 't9',  memberId: 'fa', description: 'First-aid kit + sunscreen',    category: 'Other',     amount: 1100,  timeLabel: '2 days ago',  dayGroup: 'Day 1'),
  const TourTransaction(id: 't10', memberId: 'sh', description: 'Water, 24 bottles',            category: 'Food',      amount: 720,   timeLabel: '2 days ago',  dayGroup: 'Day 1'),
];
