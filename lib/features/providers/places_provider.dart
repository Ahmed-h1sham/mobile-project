import '../../core/data/mock_data.dart';
import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';

class PlacesProvider extends AppChangeNotifier {
  PlacesProvider(this._repository, this._firebaseService)
      : _allPlaces = _repository.loadPlaces(),
        _reviews = _repository.loadReviews(),
        super('PlacesProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  final List<Place> _allPlaces;
  final List<Review> _reviews;
  String _query = '';
  PlaceCategory? _selectedCategory;
  double _maxDistance = 10;

  List<Place> get filteredPlaces => _allPlaces.where((place) {
        final matchesQuery = _query.isEmpty ||
            place.title.toLowerCase().contains(_query.toLowerCase()) ||
            place.description.toLowerCase().contains(_query.toLowerCase()) ||
            place.tags.any(
              (tag) => tag.toLowerCase().contains(_query.toLowerCase()),
            );
        final matchesCategory =
            _selectedCategory == null || place.category == _selectedCategory;
        final matchesDistance = place.distanceKm <= _maxDistance;
        return matchesQuery && matchesCategory && matchesDistance;
      }).toList();

  List<Place> get allPlaces => _allPlaces;
  String get query => _query;
  PlaceCategory? get selectedCategory => _selectedCategory;
  double get maxDistance => _maxDistance;

  Place getPlace(String id) => _allPlaces.firstWhere((place) => place.id == id);

  List<Review> reviewsForPlace(String placeId) {
    return _reviews.where((review) => review.placeId == placeId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void updateSearch(String value) {
    _query = value;
    notifyChange('updated search query');
  }

  void updateCategory(PlaceCategory? category) {
    _selectedCategory = category;
    notifyChange('updated category to ${category?.name ?? 'all'}');
  }

  void updateDistance(double distance) {
    _maxDistance = distance;
    notifyChange('updated distance to ${distance.toStringAsFixed(1)}km');
  }

  void addPlace(Place place) {
    _allPlaces.insert(0, place);
    _repository.savePlaces(_allPlaces);
    _firebaseService.upsertPlace(place);
    notifyChange('added place ${place.title}');
  }

  void addReview({
    required String placeId,
    required String comment,
    required double rating,
    required String userName,
  }) {
    final review = Review(
      id: 'r${_reviews.length + 1}',
      placeId: placeId,
      userId: MockData.currentUserId,
      userName: userName,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      helpfulCount: 0,
    );
    _reviews.insert(
      0,
      review,
    );
    _repository.saveReviews(_reviews);
    _firebaseService.upsertReview(review);
    notifyChange('added review for $placeId');
  }

  void editReview({
    required String reviewId,
    required String comment,
    required double rating,
  }) {
    final index = _reviews.indexWhere((review) => review.id == reviewId);
    if (index == -1) {
      return;
    }

    final current = _reviews[index];
    _reviews[index] = Review(
      id: current.id,
      placeId: current.placeId,
      userId: current.userId,
      userName: current.userName,
      rating: rating,
      comment: comment,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
      helpfulCount: current.helpfulCount,
    );
    _repository.saveReviews(_reviews);
    _firebaseService.upsertReview(_reviews[index]);
    notifyChange('edited review $reviewId');
  }

  void deleteReview(String reviewId) {
    _reviews.removeWhere((review) => review.id == reviewId);
    _repository.saveReviews(_reviews);
    _firebaseService.deleteReview(reviewId);
    notifyChange('deleted review $reviewId');
  }
}
