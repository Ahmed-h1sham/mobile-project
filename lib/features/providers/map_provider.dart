import '../../core/debug/app_change_notifier.dart';
import '../../core/services/app_services.dart';

class MapProvider extends AppChangeNotifier {
  MapProvider(this._repository)
      : _activePlaceId = _repository.loadActivePlaceId(),
        _nearMeEnabled = _repository.loadNearMeEnabled(),
        super('MapProvider');

  final AppRepository _repository;
  String _activePlaceId;
  bool _nearMeEnabled;
  final List<String> _activeFilters = ['Top Rated', 'Restaurants', 'Parks'];

  String get activePlaceId => _activePlaceId;
  bool get nearMeEnabled => _nearMeEnabled;
  List<String> get activeFilters => _activeFilters;

  void focusPlace(String placeId) {
    _activePlaceId = placeId;
    _repository.saveActivePlaceId(placeId);
    notifyChange('focused place $placeId');
  }

  void toggleNearMe() {
    _nearMeEnabled = !_nearMeEnabled;
    _repository.saveNearMeEnabled(_nearMeEnabled);
    notifyChange('toggled near me to $_nearMeEnabled');
  }
}
