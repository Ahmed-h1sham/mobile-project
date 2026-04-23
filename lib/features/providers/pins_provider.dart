import '../../core/data/mock_data.dart';
import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';
import 'premium_provider.dart';

class PinsProvider extends AppChangeNotifier {
  PinsProvider(this._repository, this._firebaseService)
      : _pins = _repository.loadPins(),
        super('PinsProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  final List<PinItem> _pins;

  List<PinItem> get pins => _pins;

  bool isPinned(String placeId) => _pins.any((pin) => pin.placeId == placeId);

  PinItem? pinForPlace(String placeId) {
    for (final pin in _pins) {
      if (pin.placeId == placeId) {
        return pin;
      }
    }
    return null;
  }

  void togglePin(String placeId, PremiumProvider premiumProvider) {
    final existing = pinForPlace(placeId);
    if (existing != null) {
      _pins.removeWhere((pin) => pin.placeId == placeId);
      _repository.savePins(_pins);
      _firebaseService.savePins(_pins, MockData.currentUserId);
      notifyChange('removed pin for $placeId');
      return;
    }

    if (_pins.length >= premiumProvider.entitlement.maxPins) {
      return;
    }

    _pins.add(
      PinItem(
        id: 'pin${_pins.length + 1}',
        userId: MockData.currentUserId,
        placeId: placeId,
        createdAt: DateTime.now(),
        reminderRadius: 1.0,
        reminderEnabled: false,
      ),
    );
    _repository.savePins(_pins);
    _firebaseService.savePins(_pins, MockData.currentUserId);
    notifyChange('added pin for $placeId');
  }

  void setReminder(String placeId, double radius, bool enabled) {
    final index = _pins.indexWhere((pin) => pin.placeId == placeId);
    if (index == -1) {
      return;
    }
    _pins[index] = _pins[index].copyWith(
      reminderRadius: radius,
      reminderEnabled: enabled,
    );
    _repository.savePins(_pins);
    _firebaseService.savePins(_pins, MockData.currentUserId);
    notifyChange('updated reminder for $placeId');
  }
}
