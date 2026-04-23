import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';

class UserProfileProvider extends AppChangeNotifier {
  UserProfileProvider(this._repository, this._firebaseService)
      : _profile = _repository.loadProfile(),
        _selectedTravelStyles = _repository.loadSelectedTravelStyles(),
        super('UserProfileProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  AppUser _profile;
  List<String> _selectedTravelStyles;

  AppUser get profile => _profile;
  List<String> get selectedTravelStyles => _selectedTravelStyles;

  void updateTravelStyles(List<String> styles) {
    _selectedTravelStyles = styles;
    _repository.saveSelectedTravelStyles(styles);
    notifyChange('updated travel styles (${styles.length})');
  }

  void saveProfile({
    required String name,
    required String bio,
    required String city,
  }) {
    _profile = _profile.copyWith(
      name: name,
      bio: bio,
      homeCity: city,
      travelPreferences: _selectedTravelStyles,
    );
    _repository.saveProfile(_profile);
    _firebaseService.upsertUserProfile(_profile);
    notifyChange('saved profile for $name');
  }

  void updateChatPrivacy(ChatPrivacy privacy) {
    _profile = _profile.copyWith(chatPrivacy: privacy);
    _repository.saveProfile(_profile);
    _firebaseService.upsertUserProfile(_profile);
    notifyChange('updated chat privacy');
  }

  void updateChatSchedule(ChatSchedule schedule) {
    _profile = _profile.copyWith(chatSchedule: schedule);
    _repository.saveProfile(_profile);
    _firebaseService.upsertUserProfile(_profile);
    notifyChange('updated chat schedule');
  }
}
