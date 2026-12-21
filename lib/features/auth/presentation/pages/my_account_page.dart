import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/widgets/page_app_bar.dart';
import '../providers/auth_provider.dart';

final accountOverviewProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
      final dio = ref.watch(dioProvider);
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.meOverview,
      );
      return response.data ?? {};
    });

class MyAccountPage extends ConsumerStatefulWidget {
  const MyAccountPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);
  static const Color _muted = Color(0xFF59797B);

  @override
  ConsumerState<MyAccountPage> createState() => _MyAccountPageState();
}

class _MyAccountPageState extends ConsumerState<MyAccountPage> {
  int _selectedTab = 0; // 0 = تبرعاتي, 1 = قنواتي

  List<dynamic> _extractList(dynamic value) {
    if (value is List) return value;
    if (value is Map) {
      if (value['data'] is List) return value['data'] as List;
      if (value['items'] is List) return value['items'] as List;
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final authState = ref.watch(authProvider);
    final overviewAsync = ref.watch(accountOverviewProvider);
    final userName = authState.user?.name ?? '';

    return Scaffold(
      backgroundColor: MyAccountPage._surface,
      appBar: const PageAppBar(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isAr ? 'حسابي' : 'My Account',
                      style: const TextStyle(
                        color: MyAccountPage._darkTeal,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAr ? 'مرحباً $userName' : 'Welcome, $userName',
                      style: const TextStyle(
                        color: MyAccountPage._muted,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Glass Segmented Switcher: تبرعاتي | قنواتي
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white),
                        boxShadow: [
                          BoxShadow(
                            color: MyAccountPage._darkTeal.withValues(
                              alpha: 0.10,
                            ),
                            offset: const Offset(0, 6),
                            blurRadius: 18,
                            spreadRadius: -6,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SegmentTab(
                              label: isAr ? 'تبرعاتي' : 'My Donations',
                              selected: _selectedTab == 0,
                              onTap: () => setState(() => _selectedTab = 0),
                            ),
                          ),
                          Expanded(
                            child: _SegmentTab(
                              label: isAr ? 'قنواتي' : 'My Channels',
                              selected: _selectedTab == 1,
                              onTap: () => setState(() => _selectedTab = 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    overviewAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: MyAccountPage._turquoise,
                          ),
                        ),
                      ),
                      error: (_, _) => Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Text(
                            isAr
                                ? 'تعذّر تحميل بيانات الحساب'
                                : 'Failed to load account data',
                            style: const TextStyle(color: MyAccountPage._muted),
                          ),
                        ),
                      ),
                      data: (data) {
                        final root = data['data'] is Map<String, dynamic>
                            ? data['data'] as Map<String, dynamic>
                            : data;
                        final donations = _extractList(root['donations']);
                        final channels = _extractList(root['channels']);

                        if (_selectedTab == 0) {
                          if (donations.isEmpty) {
                            return _EmptyState(
                              icon: Icons.favorite_border_rounded,
                              message: isAr
                                  ? 'لا توجد تبرعات مسجلة بعد'
                                  : 'No donations recorded yet',
                            );
                          }
                          return Column(
                            children: donations
                                .whereType<Map<String, dynamic>>()
                                .map((d) => _DonationCard(data: d, isAr: isAr))
                                .toList(),
                          );
                        } else {
                          if (channels.isEmpty) {
                            return _EmptyState(
                              icon: Icons.forum_outlined,
                              message: isAr
                                  ? 'لا توجد قنوات كفالة نشطة بعد'
                                  : 'No active sponsorship channels yet',
                            );
                          }
                          return Column(
                            children: channels
                                .whereType<Map<String, dynamic>>()
                                .map((c) => _ChannelRow(data: c, isAr: isAr))
                                .toList(),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Sign Out Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (!context.mounted) return;
                  context.pop();
                },
                icon: const Icon(
                  Icons.logout_rounded,
                  color: MyAccountPage._darkTeal,
                  size: 18,
                ),
                label: Text(
                  isAr ? 'خروج' : 'Sign Out',
                  style: const TextStyle(
                    color: MyAccountPage._darkTeal,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? MyAccountPage._turquoise.withValues(alpha: 0.20)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? MyAccountPage._darkTeal : MyAccountPage._muted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DonationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isAr;

  const _DonationCard({required this.data, required this.isAr});

  @override
  Widget build(BuildContext context) {
    final amount = data['amount']?.toString() ?? '0';
    final purpose = data['purpose']?.toString() ?? '';
    final projectTitle = data['project_title']?.toString();
    final date = data['created_at']?.toString() ?? '';
    final refCode = data['reference']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: MyAccountPage._darkTeal.withValues(alpha: 0.07),
            offset: const Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '£ $amount',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: MyAccountPage._darkTeal,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (purpose.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F6F6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    purpose,
                    style: const TextStyle(
                      color: MyAccountPage._darkTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (projectTitle != null && projectTitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              projectTitle,
              style: const TextStyle(
                color: MyAccountPage._darkTeal,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE3EEEE)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: const TextStyle(
                  color: MyAccountPage._muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                refCode,
                style: const TextStyle(
                  color: MyAccountPage._muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChannelRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isAr;

  const _ChannelRow({required this.data, required this.isAr});

  @override
  Widget build(BuildContext context) {
    final name = data['name']?.toString() ?? (isAr ? 'قناة كفالة' : 'Channel');
    final status = data['status']?.toString() ?? (isAr ? 'نشط' : 'Active');
    final preview = data['last_message']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: MyAccountPage._darkTeal.withValues(alpha: 0.07),
            offset: const Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFFE0F7F6),
            child: Icon(Icons.person_outline, color: MyAccountPage._darkTeal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: MyAccountPage._darkTeal,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: MyAccountPage._darkTeal,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MyAccountPage._muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: MyAccountPage._muted,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 42, color: MyAccountPage._turquoise),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MyAccountPage._muted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
