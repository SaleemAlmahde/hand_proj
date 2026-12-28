import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:material_ui/material_ui.dart';

class DonationsPage extends StatelessWidget {
  const DonationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const PageAppBar(),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 100),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.secondary.withValues(alpha: 0.14),
                      border: Border.all(
                        color: colors.secondary.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Icon(
                      Icons.volunteer_activism_outlined,
                      size: 40,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: ShapeDecoration(
                      color: colors.primary.withValues(alpha: 0.08),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      isAr ? 'قريباً' : 'Coming Soon',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    header: true,
                    child: Text(
                      isAr ? 'التبرع الإلكتروني' : 'Online Donations',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isAr
                        ? 'نعمل حالياً على تجهيز بوابة التبرع لتتمكن من المساهمة بأمان وسهولة في مشاريعنا.'
                        : 'We are currently preparing the donation experience so you can contribute safely and easily.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go('/projects'),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      minimumSize: const Size(180, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      isAr ? 'تصفح المشاريع' : 'Browse Projects',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
