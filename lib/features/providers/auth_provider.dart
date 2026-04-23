import '../../core/data/mock_data.dart';
import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';

class AuthProvider extends AppChangeNotifier {
  AuthProvider(this._repository, this._firebaseService)
      : _currentUser = _repository.loadCurrentUser(),
        super('AuthProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _currentUser?.id == 'guest';

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final authError = await _firebaseService.signIn(
      email: email,
      password: password,
    );
    if (authError != null) {
      return authError;
    }
    _currentUser = MockData.user;
    _repository.saveCurrentUser(_currentUser);
    await _firebaseService.upsertUserProfile(_currentUser!);
    notifyChange('signed in as ${_currentUser?.email}');
    return null;
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required List<String> preferences,
  }) async {
    final authError = await _firebaseService.signUp(
      email: email,
      password: password,
    );
    if (authError != null) {
      return authError;
    }
    _currentUser = MockData.user.copyWith(
      name: name,
      email: email,
      travelPreferences: preferences,
    );
    _repository.saveCurrentUser(_currentUser);
    await _firebaseService.upsertUserProfile(_currentUser!);
    notifyChange('created user $email');
    return null;
  }

  void signInAsGuest() {
    _currentUser = MockData.guestUser;
    _repository.saveCurrentUser(_currentUser);
    notifyChange('signed in as guest');
  }

  Future<void> signOut() async {
    await _firebaseService.signOut();
    _currentUser = null;
    _repository.saveCurrentUser(null);
    notifyChange('signed out');
  }
}
