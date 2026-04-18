import 'package:flutter/material.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';

class MemberAvatar extends StatelessWidget {
  final Member member;
  final double size;
  final bool ring;

  const MemberAvatar({
    super.key,
    required this.member,
    this.size = 36,
    this.ring = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: member.tint,
        boxShadow: ring
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 0,
                  spreadRadius: 1.5,
                  offset: Offset.zero,
                ),
                BoxShadow(
                  color: Colors.white,
                  blurRadius: 0,
                  spreadRadius: 2,
                  offset: Offset.zero,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          member.initials,
          style: mono(
            size: size * 0.32,
            weight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

class AvatarStack extends StatelessWidget {
  final List<Member> members;
  final double size;
  final int max;

  const AvatarStack({
    super.key,
    required this.members,
    this.size = 28,
    this.max = 5,
  });

  @override
  Widget build(BuildContext context) {
    final show = members.take(max).toList();
    final extra = members.length - show.length;
    return SizedBox(
      height: size,
      width: size + (show.length - 1) * size * 0.65 + (extra > 0 ? size * 0.65 : 0),
      child: Stack(
        children: [
          for (int i = 0; i < show.length; i++)
            Positioned(
              left: i * size * 0.65,
              child: MemberAvatar(member: show[i], size: size, ring: true),
            ),
          if (extra > 0)
            Positioned(
              left: show.length * size * 0.65,
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1A1613),
                ),
                child: Center(
                  child: Text(
                    '+$extra',
                    style: mono(
                      size: size * 0.35,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
