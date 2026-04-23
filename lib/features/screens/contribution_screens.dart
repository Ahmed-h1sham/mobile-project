import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/widgets/common.dart';
import '../providers/app_providers.dart';

class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  PlaceCategory _category = PlaceCategory.cafe;
  String? _selectedMediaPath;
  String? _selectedMediaName;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'mp4', 'mov'],
    );
    if (result == null || result.files.isEmpty) {
      return;
    }
    final file = result.files.first;
    setState(() {
      _selectedMediaPath = file.path;
      _selectedMediaName = file.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Add Place',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          InlineInfoCard(
            title: 'Contribution flow',
            body: _selectedMediaPath == null
                ? 'Pick a real local image or video file to attach to this place submission.'
                : 'Selected media: ${_selectedMediaName ?? 'attached file'}',
            icon: Icons.cloud_upload_outlined,
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: _pickMedia,
            borderRadius: BorderRadius.circular(28),
            child: Ink(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: _selectedMediaPath == null
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_camera_back_outlined, size: 40),
                          SizedBox(height: 8),
                          Text('Tap to choose photo or video'),
                        ],
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppRemoteImage(
                            imageUrl: _selectedMediaPath!,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: FilledButton.icon(
                              onPressed: _pickMedia,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Replace'),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(label: 'Place name', controller: _nameController),
          const SizedBox(height: 14),
          DropdownButtonFormField<PlaceCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: PlaceCategory.values
                .map((category) => DropdownMenuItem(
                      value: category,
                      child: Text(category.name),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Story / Description',
            controller: _descriptionController,
            maxLines: 5,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              final placesProvider = context.read<PlacesProvider>();
              final services = context.read<AppServices>();
              final placeId = 'p${placesProvider.allPlaces.length + 1}';
              final uploadedMediaUrl = _selectedMediaPath == null
                  ? null
                  : await services.firebaseService.uploadPlaceMedia(
                        localPath: _selectedMediaPath!,
                        placeId: placeId,
                      );
              final place = Place(
                id: placeId,
                ownerId: 'u1',
                title: _nameController.text.isEmpty ? 'New Hidden Gem' : _nameController.text,
                description: _descriptionController.text.isEmpty
                    ? 'A freshly added neighborhood find with a strong local point of view.'
                    : _descriptionController.text,
                category: _category,
                tags: const ['New', 'Community Pick'],
                coordinates: const Offset(41.39, 2.17),
                address: 'Shared by the community',
                rating: 4.7,
                reviewCount: 0,
                mediaUrls: [
                  uploadedMediaUrl ??
                      _selectedMediaPath ??
                      'https://images.unsplash.com/photo-1521017432531-fbd92d768814?w=1200',
                ],
                tips: const ['Ask the owner what the regulars order first.'],
                recommendedDishes: const ['House special'],
                badges: const ['New Place'],
                priceLevel: 2,
                isSponsored: false,
                distanceKm: 1.3,
              );
              if (!context.mounted) {
                return;
              }
              placesProvider.addPlace(place);
              context.go('/add-place/success?title=${Uri.encodeComponent(place.title)}');
            },
            child: const Text('Submit Place'),
          ),
        ],
      ),
    );
  }
}

class AddPlaceSuccessScreen extends StatelessWidget {
  const AddPlaceSuccessScreen({super.key, required this.placeTitle});

  final String placeTitle;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Submission Sent',
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.celebration_outlined, size: 54),
                      const SizedBox(height: 16),
                      Text('You added $placeTitle', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 10),
                      Text(
                        'Your contribution is ready to inspire locals and travelers looking for something more personal.',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            CTAButtonRow(
              primaryLabel: 'Back to Explore',
              primaryAction: () => context.go('/explore'),
              secondaryLabel: 'Share this Place',
              secondaryAction: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share action ready for integration.')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
