import 'package:go_router/go_router.dart';

import '../../features/providers/app_providers.dart';
import '../../features/screens/auth_screens.dart';
import '../../features/screens/chat_screens.dart';
import '../../features/screens/contribution_screens.dart';
import '../../features/screens/explore_screens.dart';
import '../../features/screens/profile_screens.dart';
import '../../features/screens/system_screens.dart';
import '../../features/shell/main_shell.dart';

class AppRouter {
  static GoRouter create(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        const publicRoutes = {'/', '/quiz', '/signup', '/login', '/forgot-password'};
        final loggedIn = authProvider.isAuthenticated;
        final goingToPublic = publicRoutes.contains(state.uri.path);

        if (!loggedIn && !goingToPublic) {
          return '/';
        }

        if (loggedIn && goingToPublic && state.uri.path != '/forgot-password') {
          return '/explore';
        }

        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (_, state) => const SplashScreen()),
        GoRoute(path: '/quiz', builder: (_, state) => const TravelStyleQuizScreen()),
        GoRoute(path: '/signup', builder: (_, state) => const SignUpScreen()),
        GoRoute(path: '/login', builder: (_, state) => const LoginScreen()),
        GoRoute(path: '/forgot-password', builder: (_, state) => const ForgotPasswordScreen()),
        ShellRoute(
          builder: (_, state, child) => MainShell(navigationShell: child),
          routes: [
            GoRoute(path: '/explore', builder: (_, state) => const ExploreScreen()),
            GoRoute(path: '/map', builder: (_, state) => const MapScreen()),
            GoRoute(path: '/add-place', builder: (_, state) => const AddPlaceScreen()),
            GoRoute(path: '/messages', builder: (_, state) => const MessagesListScreen()),
            GoRoute(path: '/profile', builder: (_, state) => const ProfileScreen()),
          ],
        ),
        GoRoute(path: '/search', builder: (_, state) => const SearchFiltersScreen()),
        GoRoute(
          path: '/place/:placeId',
          builder: (_, state) => PlaceDetailScreen(placeId: state.pathParameters['placeId']!),
        ),
        GoRoute(
          path: '/place/:placeId/reviews',
          builder: (_, state) => PlaceReviewsScreen(placeId: state.pathParameters['placeId']!),
        ),
        GoRoute(
          path: '/place/:placeId/reviews/write',
          builder: (_, state) => ReviewEditorScreen(
            placeId: state.pathParameters['placeId']!,
            reviewId: state.uri.queryParameters['review'],
          ),
        ),
        GoRoute(
          path: '/add-place/success',
          builder: (_, state) => AddPlaceSuccessScreen(
            placeTitle: state.uri.queryParameters['title'] ?? 'Your new place',
          ),
        ),
        GoRoute(path: '/chat/new', builder: (_, state) => const NewChatScreen()),
        GoRoute(
          path: '/chat/:threadId',
          builder: (_, state) => ChatScreen(threadId: state.pathParameters['threadId']!),
        ),
        GoRoute(path: '/chat/privacy', builder: (_, state) => const ChatPrivacyScreen()),
        GoRoute(path: '/ai-guide', builder: (_, state) => const AiGuideScreen()),
        GoRoute(path: '/notifications', builder: (_, state) => const NotificationsScreen()),
        GoRoute(path: '/settings', builder: (_, state) => const SettingsPrivacyScreen()),
        GoRoute(
          path: '/location-reminder/:placeId',
          builder: (_, state) => LocationReminderScreen(placeId: state.pathParameters['placeId']!),
        ),
        GoRoute(path: '/premium', builder: (_, state) => const PremiumUpgradeScreen()),
        GoRoute(path: '/saved', builder: (_, state) => const SavedPlacesScreen()),
        GoRoute(path: '/profile/edit', builder: (_, state) => const EditProfileScreen()),
        GoRoute(path: '/super-user', builder: (_, state) => const SuperUserAchievementScreen()),
        GoRoute(path: '/project-overview', builder: (_, state) => const ProjectOverviewScreen()),
        GoRoute(path: '/demo-flow', builder: (_, state) => const DemoFlowScreen()),
      ],
    );
  }
}
