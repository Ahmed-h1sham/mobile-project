import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/models.dart';
import '../../core/widgets/common.dart';
import '../providers/app_providers.dart';

class AiGuideScreen extends StatefulWidget {
  const AiGuideScreen({super.key});

  @override
  State<AiGuideScreen> createState() => _AiGuideScreenState();
}

class _AiGuideScreenState extends State<AiGuideScreen> {
  final _controller = TextEditingController(text: 'I want a cozy low-budget evening with a sunset view.');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AiGuideProvider>();

    return PageScaffold(
      title: 'AI Local Guide',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...provider.profile.interests.map((item) => BadgeChip(item)),
                    BadgeChip(provider.profile.budget),
                    const BadgeChip('Near Me'),
                  ],
                ),
                const SizedBox(height: 16),
                InlineInfoCard(
                  title: provider.isAiConfigured
                      ? (provider.usingLiveAi
                          ? 'Live AI is active'
                          : 'AI key detected')
                      : 'Using local AI fallback',
                  body: provider.isAiConfigured
                      ? 'This build can call a real external AI API when you launch with `--dart-define=OPENAI_API_KEY=...`.'
                      : 'No API key was provided, so the assistant is using stored fallback suggestions and preference tracking.',
                  icon: provider.isAiConfigured
                      ? Icons.cloud_done_outlined
                      : Icons.memory_outlined,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: provider.conversation.length,
              itemBuilder: (context, index) {
                final text = provider.conversation[index];
                final mine = text.startsWith('You:');
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: mine ? Theme.of(context).colorScheme.primary : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      text,
                      style: TextStyle(color: mine ? Colors.white : null),
                    ),
                  ),
                );
              },
            ),
          ),
          if (provider.loading) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ask for a local plan',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: provider.loading
                      ? null
                      : () async {
                          await provider.ask(_controller.text);
                          _controller.clear();
                        },
                  icon: const Icon(Icons.auto_awesome_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();
    return PageScaffold(
      title: 'Notifications',
      actions: [
        TextButton(
          onPressed: provider.markAllRead,
          child: const Text('Mark all read'),
        ),
      ],
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: provider.items.length,
        separatorBuilder: (_, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = provider.items[index];
          return NotificationTile(
            item: item,
            onTap: () {
              provider.markRead(item.id);
              context.go(item.deepLink);
            },
          );
        },
      ),
    );
  }
}

class SettingsPrivacyScreen extends StatefulWidget {
  const SettingsPrivacyScreen({super.key});

  @override
  State<SettingsPrivacyScreen> createState() => _SettingsPrivacyScreenState();
}

class _SettingsPrivacyScreenState extends State<SettingsPrivacyScreen> {
  bool _push = true;
  bool _nearbyAlerts = true;
  bool _activityStatus = true;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return PageScaffold(
      title: 'Settings & Privacy',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Chat Privacy', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: const Text('Allow messages'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go('/chat/privacy'),
          ),
          const SizedBox(height: 18),
          Text('Notifications', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            value: _push,
            onChanged: (value) => setState(() => _push = value),
            title: const Text('Push notifications'),
          ),
          SwitchListTile(
            value: _nearbyAlerts,
            onChanged: (value) => setState(() => _nearbyAlerts = value),
            title: const Text('Nearby alerts'),
          ),
          SwitchListTile(
            value: _activityStatus,
            onChanged: (value) => setState(() => _activityStatus = value),
            title: const Text('Activity status visibility'),
          ),
          const SizedBox(height: 18),
          CTAButtonRow(
            primaryLabel: 'Open Premium',
            primaryAction: () => context.go('/premium'),
            secondaryLabel: 'Sign Out',
            secondaryAction: () {
              auth.signOut().then((_) {
                if (context.mounted) {
                  context.go('/');
                }
              });
            },
          ),
        ],
      ),
    );
  }
}

class LocationReminderScreen extends StatefulWidget {
  const LocationReminderScreen({super.key, required this.placeId});

  final String placeId;

  @override
  State<LocationReminderScreen> createState() => _LocationReminderScreenState();
}

class _LocationReminderScreenState extends State<LocationReminderScreen> {
  double _radius = 1.0;
  bool _enabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pin = context.read<PinsProvider>().pinForPlace(widget.placeId);
    if (pin != null) {
      _radius = pin.reminderRadius;
      _enabled = pin.reminderEnabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    final place = context.watch<PlacesProvider>().getPlace(widget.placeId);
    final reminderProvider = context.watch<ReminderProvider>();
    final pin = context.watch<PinsProvider>().pinForPlace(widget.placeId);
    return PageScaffold(
      title: 'Location Reminder',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          InlineInfoCard(
            title: place.title,
            body: 'Set a radius and LikeALocal will surface a nearby alert when you are close enough.',
            icon: Icons.location_searching_outlined,
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
            title: const Text('Enable reminder'),
          ),
          const SizedBox(height: 8),
          Text('Radius: ${_radius.toStringAsFixed(1)} km'),
          Slider(
            value: _radius,
            min: 0.5,
            max: 5,
            divisions: 9,
            onChanged: (value) => setState(() => _radius = value),
          ),
          const SizedBox(height: 10),
          const InlineInfoCard(
            title: 'Notification preview',
            body: 'You are close to your saved local spot. Open LikeALocal for directions and insider tips.',
            icon: Icons.notifications_active_outlined,
          ),
          if (reminderProvider.lastStatus != null) ...[
            const SizedBox(height: 16),
            InlineInfoCard(
              title: reminderProvider.lastStatus!,
              body: reminderProvider.lastDistanceKm == null
                  ? 'No distance measurement yet.'
                  : 'Last distance check: ${reminderProvider.lastDistanceKm!.toStringAsFixed(2)} km.${reminderProvider.usedFallbackLocation ? ' Using demo fallback location.' : ''}',
              icon: reminderProvider.usedFallbackLocation
                  ? Icons.pin_drop_outlined
                  : Icons.my_location_rounded,
            ),
          ],
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: reminderProvider.checking || pin == null
                ? null
                : () async {
                    final result = await context
                        .read<ReminderProvider>()
                        .checkPlaceReminder(
                          place: place,
                          pin: pin,
                          notificationsProvider:
                              context.read<NotificationsProvider>(),
                        );
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result.message)),
                    );
                  },
            icon: const Icon(Icons.radar_outlined),
            label: const Text('Check My Distance Now'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final pinsProvider = context.read<PinsProvider>();
              if (!pinsProvider.isPinned(widget.placeId)) {
                pinsProvider.togglePin(
                  widget.placeId,
                  context.read<PremiumProvider>(),
                );
              }
              pinsProvider.setReminder(widget.placeId, _radius, _enabled);
              context.read<NotificationsProvider>().push(
                    AppNotification(
                      id: 'n${DateTime.now().millisecondsSinceEpoch}',
                      userId: MockData.currentUserId,
                      type: NotificationType.nearby,
                      title: 'Reminder saved',
                      body: 'We will alert you when you are near ${place.title}.',
                      deepLink: '/place/${place.id}',
                      isRead: false,
                      createdAt: DateTime.now(),
                    ),
                  );
              context.go('/saved');
            },
            child: const Text('Save Reminder'),
          ),
        ],
      ),
    );
  }
}

class PremiumUpgradeScreen extends StatelessWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumProvider>();
    return PageScaffold(
      title: 'Premium Upgrade',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const EditorialHero(
            imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200',
            title: 'Unlock the soul of the city',
            subtitle: 'Unlimited pins, AI priority, offline maps, and an ad-free experience for deep explorers.',
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _PlanCard(title: 'Free', features: const ['5 pins', '10 chat messages', 'Standard AI'])),
              const SizedBox(width: 12),
              Expanded(
                child: _PlanCard(
                  title: 'Premium',
                  features: const ['Unlimited pins', 'Unlimited chat', 'Priority AI', 'Offline maps'],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            premium.entitlement.isPremium ? 'You are currently premium.' : 'You are currently on the free tier.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: premium.entitlement.isPremium ? null : premium.upgrade,
            child: const Text('Subscribe Now'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: premium.entitlement.isPremium ? premium.downgradeToFree : null,
            child: const Text('Restore / Toggle Plan'),
          ),
        ],
      ),
    );
  }
}

class ProjectOverviewScreen extends StatelessWidget {
  const ProjectOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Project Overview',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const InlineInfoCard(
            title: 'LikeALocal Milestone Build',
            body:
                'This app implements the course idea from the PDFs: local discovery, contributor chat, AI guidance, saved places, reminders, super users, and premium limits.',
            icon: Icons.description_outlined,
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Implemented Modules',
            subtitle: 'Mapped directly from the milestone report and project brief.',
          ),
          const SizedBox(height: 12),
          Wrap(
            children: const [
              BadgeChip('Auth & Onboarding'),
              BadgeChip('Explore Feed'),
              BadgeChip('Interactive Map'),
              BadgeChip('Place Reviews'),
              BadgeChip('Add Place'),
              BadgeChip('Chat & Privacy'),
              BadgeChip('AI Guide'),
              BadgeChip('Notifications'),
              BadgeChip('Saved Places'),
              BadgeChip('Super User'),
              BadgeChip('Premium Upgrade'),
            ],
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Course-Demo Architecture',
            subtitle: 'The app stays runnable while keeping the structure ready for real integrations.',
          ),
          const SizedBox(height: 12),
          const InlineInfoCard(
            title: 'Current implementation approach',
            body:
                'Provider drives app state, GoRouter handles navigation, local persistence keeps app state across launches, and AI can switch to a real API when credentials are provided.',
            icon: Icons.account_tree_outlined,
          ),
          const SizedBox(height: 18),
          CTAButtonRow(
            primaryLabel: 'Open AI Guide',
            primaryAction: () => context.go('/ai-guide'),
            secondaryLabel: 'Demo Flow',
            secondaryAction: () => context.go('/demo-flow'),
          ),
        ],
      ),
    );
  }
}

class DemoFlowScreen extends StatelessWidget {
  const DemoFlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Open the splash screen and onboarding quiz to introduce the app concept.',
      'Sign in, then show the explore feed and filters with a few hidden gems.',
      'Open a place detail, pin it, and configure a location reminder.',
      'Use Alerts from Explore or Check My Distance Now to trigger reminder behavior.',
      'Show the Add Place flow with local media selection and saved submission.',
      'Finish with chat, AI Guide, notifications, super user, and premium upgrade.',
    ];

    return PageScaffold(
      title: 'Demo Flow',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const InlineInfoCard(
            title: 'Screen recording path',
            body:
                'Use this order for a clean in-class demo that matches the assignment brief and milestone report.',
            icon: Icons.video_camera_front_outlined,
          ),
          const SizedBox(height: 18),
          ...List.generate(
            steps.length,
            (index) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text('Step ${index + 1}'),
                subtitle: Text(steps[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.features});

  final String title;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_rounded, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(feature)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
