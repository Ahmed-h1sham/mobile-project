import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../providers/app_providers.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileProvider>().profile;
    final pins = context.watch<PinsProvider>().pins;
    return PageScaffold(
      title: 'Profile',
      actions: [
        IconButton(
          onPressed: () => context.go('/settings'),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              children: [
                AppAvatar(imageUrl: profile.avatarUrl, radius: 38),
                const SizedBox(height: 12),
                Text(profile.name, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(profile.bio, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    BadgeChip(profile.isSuperUser ? 'Elite Explorer' : 'Explorer'),
                    BadgeChip(profile.homeCity),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Places Added', value: '12')),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Tips Shared', value: '48')),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Pinned', value: '${pins.length}')),
            ],
          ),
          const SizedBox(height: 18),
          InlineInfoCard(
            title: 'Explorer Status',
            body: 'Contribution score ${profile.contributionScore}. Your posts are boosted and your premium perks are active.',
            icon: Icons.workspace_premium_outlined,
          ),
          const SizedBox(height: 18),
          CTAButtonRow(
            primaryLabel: 'Edit Profile',
            primaryAction: () => context.go('/profile/edit'),
            secondaryLabel: 'Saved Places',
            secondaryAction: () => context.go('/saved'),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => context.go('/super-user'),
            icon: const Icon(Icons.workspace_premium_outlined),
            label: const Text('View Super User Perks'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.go('/project-overview'),
            icon: const Icon(Icons.auto_stories_outlined),
            label: const Text('Project Overview'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _cityController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = context.read<UserProfileProvider>().profile;
    _nameController.text = profile.name;
    _bioController.text = profile.bio;
    _cityController.text = profile.homeCity;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Edit Profile',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 42,
              child: Icon(Icons.camera_alt_outlined),
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(label: 'Display name', controller: _nameController),
          const SizedBox(height: 14),
          AppTextField(label: 'Bio', controller: _bioController, maxLines: 4),
          const SizedBox(height: 14),
          AppTextField(label: 'Home city', controller: _cityController),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              context.read<UserProfileProvider>().saveProfile(
                    name: _nameController.text,
                    bio: _bioController.text,
                    city: _cityController.text,
                  );
              context.pop();
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pinsProvider = context.watch<PinsProvider>();
    final placesProvider = context.watch<PlacesProvider>();
    final pinnedPlaces = pinsProvider.pins
        .map((pin) => placesProvider.getPlace(pin.placeId))
        .toList();

    return PageScaffold(
      title: 'Saved Places',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: pinnedPlaces.isEmpty
            ? <Widget>[
                EmptyStateCard(
                  title: 'No saved places yet',
                  message: 'Pin a few hidden gems and they will appear here for quick planning.',
                  actionLabel: 'Go Explore',
                  onAction: () => context.go('/explore'),
                ),
              ]
            : pinnedPlaces
                .map<Widget>(
                  (place) => PlaceCard(
                    place: place,
                    onTap: () => context.go('/place/${place.id}'),
                    trailing: IconButton(
                      onPressed: () => pinsProvider.togglePin(
                        place.id,
                        context.read<PremiumProvider>(),
                      ),
                      icon: const Icon(Icons.bookmark_remove_outlined),
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}

class SuperUserAchievementScreen extends StatelessWidget {
  const SuperUserAchievementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Super User',
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE2B86E), Color(0xFFF6DFB3)],
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.workspace_premium, size: 64),
                    const SizedBox(height: 20),
                    Text('Super User unlocked', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 10),
                    const Text(
                      'Your tips, reviews, and chats are lifting the whole community. Your posts now appear higher in the feed.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            CTAButtonRow(
              primaryLabel: 'Share Achievement',
              primaryAction: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Achievement share action ready.')),
              ),
              secondaryLabel: 'Back to Profile',
              secondaryAction: () => context.go('/profile'),
            ),
          ],
        ),
      ),
    );
  }
}
