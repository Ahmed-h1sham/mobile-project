import '../../core/data/mock_data.dart';
import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';

class PremiumProvider extends AppChangeNotifier {
  PremiumProvider(this._repository, this._firebaseService)
      : _entitlement = _repository.loadPremiumEntitlement(),
        super('PremiumProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  PremiumEntitlement _entitlement;

  PremiumEntitlement get entitlement => _entitlement;

  void downgradeToFree() {
    _entitlement = const PremiumEntitlement(
      maxPins: 5,
      dailyMessages: 10,
      offlineMaps: false,
      aiPriority: false,
      isPremium: false,
    );
    _repository.savePremiumEntitlement(_entitlement);
    _firebaseService.savePremiumEntitlement(_entitlement, MockData.currentUserId);
    notifyChange('downgraded to free');
  }

  void upgrade() {
    _entitlement = MockData.entitlements;
    _repository.savePremiumEntitlement(_entitlement);
    _firebaseService.savePremiumEntitlement(_entitlement, MockData.currentUserId);
    notifyChange('upgraded to premium');
  }
}
