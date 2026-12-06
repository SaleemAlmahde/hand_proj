import 'package:flutter/material.dart';

class HomeAppBar extends StatelessWidget {
  final String organizationName;
  final String subtitle;

  const HomeAppBar({
    super.key,
    required this.organizationName,
    required this.subtitle,
  });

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
          children: [
            Expanded(
              child: _RightColumn(
                organizationName: organizationName,
                subtitle: subtitle,
              ),
            ),
            const SizedBox(width: 12),
            const _LogoBlock(),
          ],
        ),
      ),
    );
  }
}

class _RightColumn extends StatelessWidget {
  final String organizationName;
  final String subtitle;

  const _RightColumn({
    required this.organizationName,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _TopActionsRow(),
        const SizedBox(height: 16),
        _TitleBlock(
          organizationName: organizationName,
          subtitle: subtitle,
        ),
      ],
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
  final String organizationName;
  final String subtitle;

  const _TitleBlock({
    required this.organizationName,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          organizationName,
          style: const TextStyle(
            color: HomeAppBar.titleColor,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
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