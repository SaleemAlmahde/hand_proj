import 'package:flutter/material.dart';

class HomeIntroSection extends StatelessWidget {
  const HomeIntroSection({super.key});

  static const String _imagePath = 'assets/images/intro_aid.jpg';
  static const String _caption = 'مساعدات إنسانية';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1.8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFD9E3E5),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_outlined,
                      size: 48,
                      color: Color(0xFF8A94A0),
                    ),
                  ),
                ),
                const _BottomGradient(),
                const _CaptionLabel(text: _caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomGradient extends StatelessWidget {
  const _BottomGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0x99000000)],
          stops: [0.55, 1.0],
        ),
      ),
    );
  }
}

class _CaptionLabel extends StatelessWidget {
  final String text;

  const _CaptionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 14,
      bottom: 12,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}