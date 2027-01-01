import 'package:go_router/go_router.dart';
import 'package:hand_proj/features/map/presentation/pages/map_page.dart';
import 'package:hand_proj/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:hand_proj/features/projects/presentation/pages/project_details_page.dart';
import 'package:hand_proj/features/reports/presentation/pages/reports_page.dart';
import 'package:hand_proj/features/stories/presentation/pages/stories_page.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/my_account_page.dart';
import '../features/auth/presentation/pages/new_password_page.dart';
import '../features/auth/presentation/pages/otp_verification_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/donations/presentation/pages/donations_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/my_channel/presentation/pages/my_channel_page.dart';
import '../features/sponsorship/domain/entities/sponsorship_request_entity.dart';
import '../features/sponsorship/presentation/pages/sponsorship_confirmation_page.dart';
import '../features/sponsorship/presentation/pages/sponsorship_request_page.dart';
import '../features/sponsorship/presentation/pages/track_sponsorship_page.dart';
import '../features/projects/presentation/pages/projects_page.dart';
import '../features/splash/presentation/pages/splash_screen.dart';
import '../features/stories/presentation/pages/story_details_page.dart';
import 'main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

// Navigator مستقل لكل تبويب
final _homeNavigatorKey = GlobalKey<NavigatorState>();
final _projectsNavigatorKey = GlobalKey<NavigatorState>();
final _donationsNavigatorKey = GlobalKey<NavigatorState>();
final _channelNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',

  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => SplashScreen(
        // onFinished: (hasSeenOnboarding) {
        //   context.go(hasSeenOnboarding ? '/home' : '/onboarding');
        // },
        onFinished: (_) => context.go('/onboarding'),
      ),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        transitionDuration: const Duration(milliseconds: 350),
        child: const OnboardingPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, navigationShell) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          child: MainShell(navigationShell: navigationShell),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;

            final curved = animation.drive(
              CurveTween(curve: Curves.easeOutCubic),
            );
            final slide = curved.drive(
              Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero),
            );

            return FadeTransition(
              opacity: curved,
              child: SlideTransition(position: slide, child: child),
            );
          },
        );
      },

      branches: [
        // 1. الرئيسية
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomePage(),
              routes: [
                GoRoute(
                  path: 'reports',
                  pageBuilder: (context, state) =>
                      _buildFadePage(state, const ReportsPage()),
                ),
                GoRoute(
                  path: 'projects/:id',
                  pageBuilder: (context, state) {
                    final projectId = int.tryParse(
                      state.pathParameters['id'] ?? '',
                    );

                    if (projectId == null) {
                      return _buildFadePage(
                        state,
                        const Scaffold(
                          body: Center(child: Text('معرّف المشروع غير صالح')),
                        ),
                      );
                    }

                    final extra = state.extra;
                    return _buildFadePage(
                      state,
                      ProjectDetailsPage(
                        projectId: projectId,
                        heroTag: 'home-project-$projectId',
                        initialImageUrl: extra is String ? extra : null,
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: 'stories',
                  pageBuilder: (context, state) =>
                      _buildFadePage(state, const StoriesPage()),
                  routes: [
                    GoRoute(
                      path: ':id',
                      pageBuilder: (context, state) {
                        final id = int.tryParse(
                          state.pathParameters['id'] ?? '',
                        );
                        if (id == null) {
                          return _buildFadePage(
                            state,
                            const Scaffold(
                              body: Center(child: Text('معرّف القصة غير صالح')),
                            ),
                          );
                        }

                        final extra = state.extra;
                        final map = extra is Map ? extra : null;
                        return _buildFadePage(
                          state,
                          StoryDetailsPage(
                            storyId: id,
                            heroTag: map?['heroTag'] is String
                                ? map!['heroTag'] as String
                                : null,
                            initialImageUrl: map?['imageUrl'] is String
                                ? map!['imageUrl'] as String
                                : null,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'map',
                  pageBuilder: (context, state) => _buildFadePage(
                    state,
                    MapPage(
                      targetLocationId: int.tryParse(
                        state.uri.queryParameters['locationId'] ?? '',
                      ),
                      targetProjectId: int.tryParse(
                        state.uri.queryParameters['projectId'] ?? '',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        // 2. المشاريع
        StatefulShellBranch(
          navigatorKey: _projectsNavigatorKey,
          routes: [
            GoRoute(
              path: '/projects',
              builder: (context, state) => const ProjectsPage(),
              routes: [
                GoRoute(
                  path: 'details/:id',
                  pageBuilder: (context, state) {
                    final projectId = int.tryParse(
                      state.pathParameters['id'] ?? '',
                    );

                    if (projectId == null) {
                      return _buildFadePage(
                        state,
                        const Scaffold(
                          body: Center(child: Text('معرّف المشروع غير صالح')),
                        ),
                      );
                    }

                    final extra = state.extra;
                    return _buildFadePage(
                      state,
                      ProjectDetailsPage(
                        projectId: projectId,
                        heroTag: 'project-$projectId',
                        initialImageUrl: extra is String ? extra : null,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // 3. التبرع
        StatefulShellBranch(
          navigatorKey: _donationsNavigatorKey,
          routes: [
            GoRoute(
              path: '/donations',
              builder: (context, state) => const DonationsPage(),
            ),
          ],
        ),

        // 4. قناتي
        StatefulShellBranch(
          navigatorKey: _channelNavigatorKey,
          routes: [
            GoRoute(
              path: '/my-channel',
              builder: (context, state) => const MyChannelPage(),
              routes: [
                GoRoute(
                  path: 'request',
                  parentNavigatorKey: _rootNavigatorKey,
                  pageBuilder: (context, state) =>
                      _buildFadePage(state, const SponsorshipRequestPage()),
                ),
                GoRoute(
                  path: 'request/confirmation',
                  parentNavigatorKey: _rootNavigatorKey,
                  redirect: (context, state) =>
                      state.extra is SponsorshipRequest ? null : '/my-channel',
                  pageBuilder: (context, state) {
                    final extra = state.extra;
                    if (extra is! SponsorshipRequest) {
                      return _buildFadePage(state, const MyChannelPage());
                    }
                    return _buildFadePage(
                      state,
                      SponsorshipConfirmationPage(request: extra),
                    );
                  },
                ),
                GoRoute(
                  path: 'track',
                  parentNavigatorKey: _rootNavigatorKey,
                  pageBuilder: (context, state) => _buildFadePage(
                    state,
                    TrackSponsorshipPage(
                      initialCode: state.uri.queryParameters['code'],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/auth/login',
      pageBuilder: (context, state) => _buildFadePage(state, const LoginPage()),
    ),
    GoRoute(
      path: '/auth/register',
      pageBuilder: (context, state) =>
          _buildFadePage(state, const RegisterPage()),
    ),
    GoRoute(
      path: '/auth/forgot-password',
      pageBuilder: (context, state) =>
          _buildFadePage(state, const ForgotPasswordPage()),
    ),
    GoRoute(
      path: '/auth/verify-otp',
      pageBuilder: (context, state) {
        final login = state.extra as String? ?? '';
        return _buildFadePage(state, OtpVerificationPage(login: login));
      },
    ),
    GoRoute(
      path: '/auth/new-password',
      pageBuilder: (context, state) {
        final resetToken = state.extra as String? ?? '';
        return _buildFadePage(state, NewPasswordPage(resetToken: resetToken));
      },
    ),
    GoRoute(
      path: '/auth/account',
      pageBuilder: (context, state) =>
          _buildFadePage(state, const MyAccountPage()),
    ),
  ],
);

CustomTransitionPage<void> _buildFadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      return FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOutCubic)),
        child: child,
      );
    },
  );
}
