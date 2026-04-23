import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/services/app_services.dart';
import 'core/theme/app_theme.dart';
import 'features/providers/app_providers.dart';

class LikeALocalApp extends StatelessWidget {
  const LikeALocalApp({
    super.key,
    required this.services,
  });

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: services),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PlacesProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MapProvider(services.repository),
        ),
        ChangeNotifierProvider(
          create: (_) => PinsProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationsProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ReminderProvider(
            services.locationService,
            services.notificationService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AiGuideProvider(
            services.repository,
            services.aiClient,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PremiumProvider(
            services.repository,
            services.firebaseService,
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          final authProvider = context.watch<AuthProvider>();
          final router = AppRouter.create(authProvider);

          return MaterialApp.router(
            title: 'LikeALocal',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            routerConfig: router,
          );
        },
      ),
    );
  }
}
