import 'package:material_ui/material_ui.dart';
import 'package:hand_proj/core/theme/app_colors.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';

class MyChannelPage extends StatefulWidget {
  const MyChannelPage({super.key});

  @override
  State<MyChannelPage> createState() => _MyChannelPageState();
}

class _MyChannelPageState extends State<MyChannelPage> {
  final _codeController = TextEditingController();
  final _codeFocusNode = FocusNode();

  void _showComingSoon() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(isAr ? 'هذه الميزة ستتوفر قريباً' : 'Coming soon'),
        ),
      );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  void _onOpenChannelPressed() {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.channelComingSoon)),
      );
  }

  static final _cardDecoration = BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: AppColors.darkTeal.withValues(alpha: 0.06),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PageAppBar(),
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          // المسافة السفلية 100 تترك فراغاً للشريط السفلي العائم في MainShell؛
          // إذا كان MainShell يحجز المساحة تلقائياً يمكنك خفضها إلى 24.
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.channelTitle,
                      style: const TextStyle(
                        color: AppColors.darkTeal,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.channelSubtitle,
                      style: const TextStyle(
                        color: AppColors.darkTeal,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _ChannelActionCard(
                decoration: _cardDecoration,
                icon: Icons.volunteer_activism_outlined,
                title: l10n.channelRequestTitle,
                subtitle: l10n.channelRequestSubtitle,
                onTap: _showComingSoon,
              ),
              const SizedBox(height: 16),
              _ChannelActionCard(
                decoration: _cardDecoration,
                icon: Icons.manage_search_rounded,
                title: l10n.channelTrackTitle,
                subtitle: l10n.channelTrackSubtitle,
                onTap: _showComingSoon,
              ),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: _cardDecoration,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => _codeFocusNode.requestFocus(),
                        borderRadius: BorderRadius.circular(16),
                        child: _ChannelCardHeader(
                          icon: Icons.forum_outlined,
                          title: l10n.channelOpenTitle,
                          subtitle: l10n.channelOpenSubtitle,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          14,
                          5,
                          5,
                          5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.key_outlined,
                              color: AppColors.darkTeal.withValues(alpha: 0.75),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _codeController,
                                focusNode: _codeFocusNode,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _onOpenChannelPressed(),
                                style: const TextStyle(
                                  color: AppColors.darkTeal,
                                  fontSize: 14,
                                ),
                                decoration: InputDecoration(
                                  hintText: l10n.channelCodeHint,
                                  hintStyle: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                  ),
                                  isDense: true,
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _onOpenChannelPressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.darkTeal,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(72, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                shape: const StadiumBorder(),
                                elevation: 0,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                l10n.channelOpenButton,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Center(
                child: Text(
                  l10n.channelNoAccountNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.darkTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelActionCard extends StatelessWidget {
  const _ChannelActionCard({
    required this.decoration,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final BoxDecoration decoration;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: _ChannelCardHeader(
              icon: icon,
              title: title,
              subtitle: subtitle,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChannelCardHeader extends StatelessWidget {
  const _ChannelCardHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.turquoise.withValues(alpha: 0.14),
            border: Border.all(
              color: AppColors.turquoise.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(icon, color: AppColors.darkTeal, size: 25),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.darkTeal,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
      ],
    );
  }
}
