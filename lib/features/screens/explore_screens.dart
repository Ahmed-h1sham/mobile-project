import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/widgets/common.dart';
import '../providers/app_providers.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final placesProvider = context.watch<PlacesProvider>();
    final notifications = context.watch<NotificationsProvider>();
    final pinsProvider = context.watch<PinsProvider>();
    final reminderProvider = context.watch<ReminderProvider>();

    return PageScaffold(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'LikeALocal',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
              IconButton(
                onPressed: () => context.go('/notifications'),
                icon: Badge(
                  label: Text('${notifications.unreadCount}'),
                  isLabelVisible: notifications.unreadCount > 0,
                  child: const Icon(Icons.notifications_none_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: placesProvider.updateSearch,
            decoration: const InputDecoration(
              hintText: 'Find hidden gems in Barcelona...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Quick Actions',
            subtitle: 'Jump into planning, saving, and AI-guided discovery.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 104,
                child: _QuickActionCard(
                  title: 'AI Guide',
                  icon: Icons.auto_awesome_rounded,
                  onTap: () => context.go('/ai-guide'),
                ),
              ),
              SizedBox(
                width: 104,
                child: _QuickActionCard(
                  title: 'Saved',
                  icon: Icons.bookmark_outline_rounded,
                  onTap: () => context.go('/saved'),
                ),
              ),
              SizedBox(
                width: 104,
                child: _QuickActionCard(
                  title: 'Premium',
                  icon: Icons.workspace_premium_outlined,
                  onTap: () => context.go('/premium'),
                ),
              ),
              SizedBox(
                width: 104,
                child: _QuickActionCard(
                  title: reminderProvider.checking ? 'Checking' : 'Alerts',
                  icon: Icons.notifications_active_outlined,
                  onTap: () async {
                    final result = await context
                        .read<ReminderProvider>()
                        .checkAllReminders(
                          pins: pinsProvider.pins,
                          places: placesProvider.allPlaces,
                          notificationsProvider:
                              context.read<NotificationsProvider>(),
                        );
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          result?.message ?? 'No active reminders to check.',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Trending Nearby',
            subtitle:
                'Editorial picks based on your style and walking radius.',
            trailing: TextButton(
              onPressed: () => context.go('/search'),
              child: const Text('Filters'),
            ),
          ),
          const SizedBox(height: 18),
          ...placesProvider.filteredPlaces.map(
            (place) => PlaceCard(
              place: place,
              onTap: () => context.go('/place/${place.id}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class SearchFiltersScreen extends StatelessWidget {
  const SearchFiltersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final placesProvider = context.watch<PlacesProvider>();
    return PageScaffold(
      title: 'Search & Filters',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            onChanged: placesProvider.updateSearch,
            decoration: const InputDecoration(
              hintText: 'Search places, dishes, moods',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Categories',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: placesProvider.selectedCategory == null,
                onSelected: (_) => placesProvider.updateCategory(null),
              ),
              ...PlaceCategory.values.map(
                (category) => FilterChip(
                  label: Text(category.name),
                  selected: placesProvider.selectedCategory == category,
                  onSelected: (_) => placesProvider.updateCategory(category),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Discovery Radius: ${placesProvider.maxDistance.toStringAsFixed(0)} km',
          ),
          Slider(
            value: placesProvider.maxDistance,
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: placesProvider.updateDistance,
          ),
          const SizedBox(height: 14),
          const SectionHeader(
            title: 'Curated Spots',
            subtitle: 'Filtered results update live.',
          ),
          const SizedBox(height: 16),
          ...placesProvider.filteredPlaces.map(
            (place) => PlaceCard(
              place: place,
              onTap: () => context.go('/place/${place.id}'),
            ),
          ),
        ],
      ),
    );
  }
}

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final placesProvider = context.watch<PlacesProvider>();
    final mapProvider = context.watch<MapProvider>();
    final activePlace = placesProvider.getPlace(mapProvider.activePlaceId);

    return PageScaffold(
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE9D7C5),
                  Color(0xFFF7EFE7),
                  Color(0xFFDCC0AA),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Map View',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: mapProvider.toggleNearMe,
                        icon: Icon(
                          mapProvider.nearMeEnabled
                              ? Icons.near_me_rounded
                              : Icons.navigation_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: mapProvider.activeFilters
                        .map((filter) => BadgeChip(filter))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Stack(
                        children: [
                          const Positioned(
                            left: 40,
                            top: 80,
                            child: _MapMarker(label: 'Cafe'),
                          ),
                          const Positioned(
                            right: 80,
                            top: 150,
                            child: _MapMarker(label: 'View'),
                          ),
                          const Positioned(
                            left: 110,
                            bottom: 130,
                            child: _MapMarker(label: 'Food'),
                          ),
                          Positioned(
                            left: 24,
                            right: 24,
                            bottom: 24,
                            child: PlaceCard(
                              place: activePlace,
                              onTap: () => context.go('/place/${activePlace.id}'),
                              trailing: IconButton(
                                onPressed: () => showModalBottomSheet<void>(
                                  context: context,
                                  showDragHandle: true,
                                  backgroundColor:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  builder: (_) =>
                                      MapPinBottomSheet(place: activePlace),
                                ),
                                icon: const Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final places = context.read<PlacesProvider>().allPlaces;
        final next = places[(DateTime.now().millisecond ~/ 100) % places.length];
        context.read<MapProvider>().focusPlace(next.id);
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.place_rounded, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(label),
        ],
      ),
    );
  }
}

class MapPinBottomSheet extends StatelessWidget {
  const MapPinBottomSheet({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AppRemoteImage(
                  imageUrl: place.mediaUrls.first,
                  height: 80,
                  width: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(place.address),
                    Text(
                      'Rating ${place.rating} - ${place.distanceKm.toStringAsFixed(1)} km',
                    ),
                    const Text('Open now'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.go('/place/${place.id}');
                  },
                  child: const Text('View Details'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context
                        .read<PinsProvider>()
                        .togglePin(place.id, context.read<PremiumProvider>());
                    Navigator.of(context).pop();
                  },
                  child: const Text('Quick Pin'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final place = context.watch<PlacesProvider>().getPlace(placeId);
    final pinsProvider = context.watch<PinsProvider>();
    final isPinned = pinsProvider.isPinned(placeId);

    return PageScaffold(
      title: place.title,
      actions: [
        IconButton(
          onPressed: () => context.go('/place/$placeId/reviews'),
          icon: const Icon(Icons.reviews_outlined),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: AppRemoteImage(
              imageUrl: place.mediaUrls.first,
              height: 260,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            children: place.badges.map((badge) => BadgeChip(badge)).toList(),
          ),
          const SizedBox(height: 10),
          Text(
            place.title,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 10),
          Text(place.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => pinsProvider.togglePin(
                    placeId,
                    context.read<PremiumProvider>(),
                  ),
                  icon: Icon(
                    isPinned
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                  label: Text(isPinned ? 'Saved' : 'Save'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/location-reminder/$placeId'),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Reminder'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Local Tips'),
          const SizedBox(height: 10),
          ...place.tips.map(
            (tip) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(tip),
            ),
          ),
          const SizedBox(height: 12),
          const SectionHeader(title: 'Recommended Dishes'),
          const SizedBox(height: 10),
          Wrap(
            children:
                place.recommendedDishes.map((dish) => BadgeChip(dish)).toList(),
          ),
        ],
      ),
    );
  }
}

class PlaceReviewsScreen extends StatelessWidget {
  const PlaceReviewsScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final placesProvider = context.watch<PlacesProvider>();
    final reviews = placesProvider.reviewsForPlace(placeId);

    return PageScaffold(
      title: 'Place Reviews',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/place/$placeId/reviews/write'),
        label: const Text('Write a Review'),
        icon: const Icon(Icons.edit_note_rounded),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const InlineInfoCard(
            title: 'Star breakdown',
            body:
                'Most visitors mention atmosphere, authenticity, and sunset timing.',
            icon: Icons.star_outline_rounded,
          ),
          const SizedBox(height: 18),
          ...reviews.map(
            (review) => Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.userName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text('${review.rating} stars'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(review.comment),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Helpful ${review.helpfulCount}'),
                        const Spacer(),
                        if (review.userId == 'u1') ...[
                          TextButton(
                            onPressed: () => context.go(
                              '/place/$placeId/reviews/write?review=${review.id}',
                            ),
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed: () =>
                                placesProvider.deleteReview(review.id),
                            child: const Text('Delete'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewEditorScreen extends StatefulWidget {
  const ReviewEditorScreen({
    super.key,
    required this.placeId,
    this.reviewId,
  });

  final String placeId;
  final String? reviewId;

  @override
  State<ReviewEditorScreen> createState() => _ReviewEditorScreenState();
}

class _ReviewEditorScreenState extends State<ReviewEditorScreen> {
  final _commentController = TextEditingController();
  double _rating = 4.5;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.reviewId != null) {
      final review = context
          .read<PlacesProvider>()
          .reviewsForPlace(widget.placeId)
          .firstWhere((item) => item.id == widget.reviewId);
      _commentController.text = review.comment;
      _rating = review.rating;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: widget.reviewId == null ? 'Write a Review' : 'Edit Review',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Rating: ${_rating.toStringAsFixed(1)}'),
          Slider(
            value: _rating,
            min: 1,
            max: 5,
            divisions: 8,
            onChanged: (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: 'Your review',
            controller: _commentController,
            maxLines: 5,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<PlacesProvider>();
              if (widget.reviewId == null) {
                provider.addReview(
                  placeId: widget.placeId,
                  comment: _commentController.text,
                  rating: _rating,
                  userName: 'Maya Soliman',
                );
              } else {
                provider.editReview(
                  reviewId: widget.reviewId!,
                  comment: _commentController.text,
                  rating: _rating,
                );
              }
              context.go('/place/${widget.placeId}/reviews');
            },
            child: const Text('Save Review'),
          ),
        ],
      ),
    );
  }
}
