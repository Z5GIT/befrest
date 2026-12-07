import 'package:flutter/material.dart';

/// The branded mark used by Befrest across receive, settings and about screens.
class LocalSendLogo extends StatelessWidget {
  final bool withText;

  const LocalSendLogo({required this.withText});

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: 156,
      height: 156,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFE7E9FF), Color(0x00DDE1FF)],
          stops: [0.12, 0.68, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5966E8).withValues(alpha: 0.17),
            blurRadius: 34,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Center(
        child: Transform.rotate(
          angle: -0.22,
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF91B7FF), Color(0xFF5364E9), Color(0xFF343EAF)],
            ).createShader(bounds),
            child: const Icon(Icons.near_me_rounded, size: 108, color: Colors.white),
          ),
        ),
      ),
    );

    if (!withText) return logo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(height: 8),
        const Text(
          'بفرست',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
