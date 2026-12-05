import 'package:flutter/material.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  static const Color primary = Color(0xFF0E7C86);
  static const Color titleColor = Color(0xFF1F2D3D);
  static const Color subtitleColor = Color(0xFF8A94A0);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            // أول عنصر = اليمين في RTL
            Expanded(child: _RightColumn()),
            SizedBox(width: 12),
            _LogoBlock(),
          ],
        ),
      ),
    );
  }
}

class _RightColumn extends StatelessWidget {
  const _RightColumn();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: const [_TopActionsRow(), SizedBox(height: 16), _TitleBlock()],
    );
  }
}

class _TopActionsRow extends StatelessWidget {
  const _TopActionsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        Icon(Icons.person, size: 28, color: HomeAppBar.primary),
        SizedBox(width: 10),
        _LanguageChip(),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      decoration: BoxDecoration(
        border: Border.all(color: HomeAppBar.primary, width: 1.3),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // أول عنصر في RTL = اليمين: EN
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'EN',
              style: TextStyle(
                color: HomeAppBar.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          // ثاني عنصر = اليسار: ع (مميّز)
          Container(
            width: 28,
            height: double.infinity,
            alignment: Alignment.center,
            color: HomeAppBar.primary,
            child: const Text(
              'ع',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: const [
        Text(
          'يدا بيد للاغاثة والتنمية',
          style: TextStyle(
            color: HomeAppBar.titleColor,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'معاً نصنع فرقاً في حياة المحتاجين',
          style: TextStyle(
            color: HomeAppBar.subtitleColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LogoBlock extends StatelessWidget {
  const _LogoBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(
            color: HomeAppBar.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.handshake_rounded,
            color: Colors.white,
            size: 46,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'HiHFAD',
          style: TextStyle(
            color: HomeAppBar.primary,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
