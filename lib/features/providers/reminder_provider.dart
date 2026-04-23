import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/location_service.dart';
import '../../core/services/notification_service.dart';
import 'notifications_provider.dart';

class ReminderCheckResult {
  const ReminderCheckResult({
    required this.message,
    required this.withinRadius,
    required this.distanceKm,
    required this.usedFallbackLocation,
  });

  final String message;
  final bool withinRadius;
  final double distanceKm;
  final bool usedFallbackLocation;
}

class ReminderProvider extends AppChangeNotifier {
  ReminderProvider(this._locationService, this._notificationService)
      : super('ReminderProvider');

  final LocationService _locationService;
  final NotificationService _notificationService;

  bool _checking = false;
  String? _lastStatus;
  double? _lastDistanceKm;
  bool _usedFallbackLocation = false;

  bool get checking => _checking;
  String? get lastStatus => _lastStatus;
  double? get lastDistanceKm => _lastDistanceKm;
  bool get usedFallbackLocation => _usedFallbackLocation;

  Future<ReminderCheckResult> checkPlaceReminder({
    required Place place,
    required PinItem pin,
    required NotificationsProvider notificationsProvider,
  }) async {
    _checking = true;
    notifyChange('checking reminder for ${place.id}');

    final snapshot = await _locationService.getCurrentLocation();
    final distance = _locationService.distanceKm(
      from: snapshot.coordinates,
      to: place.coordinates,
    );
    final withinRadius = distance <= pin.reminderRadius;

    if (withinRadius && pin.reminderEnabled) {
      final title = 'You are near ${place.title}';
      final body =
          'Open LikeALocal for insider tips and directions. Distance ${distance.toStringAsFixed(2)} km.';

      notificationsProvider.push(
        AppNotification(
          id: 'nearby_${place.id}_${DateTime.now().millisecondsSinceEpoch}',
          userId: pin.userId,
          type: NotificationType.nearby,
          title: title,
          body: body,
          deepLink: '/place/${place.id}',
          isRead: false,
          createdAt: DateTime.now(),
        ),
      );

      await _notificationService.showReminderNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        payload: '/place/${place.id}',
      );
    }

    _lastDistanceKm = distance;
    _usedFallbackLocation = snapshot.isFallback;
    _lastStatus = withinRadius
        ? 'Inside reminder radius for ${place.title}'
        : 'Not close enough yet for ${place.title}';
    _checking = false;
    notifyChange('checked reminder for ${place.id}');

    return ReminderCheckResult(
      message: _lastStatus!,
      withinRadius: withinRadius,
      distanceKm: distance,
      usedFallbackLocation: snapshot.isFallback,
    );
  }

  Future<ReminderCheckResult?> checkAllReminders({
    required List<PinItem> pins,
    required List<Place> places,
    required NotificationsProvider notificationsProvider,
  }) async {
    final activePins = pins.where((pin) => pin.reminderEnabled).toList();
    if (activePins.isEmpty) {
      _lastStatus = 'No active reminders to check.';
      notifyChange('checked all reminders with no active pins');
      return null;
    }

    ReminderCheckResult? bestMatch;
    for (final pin in activePins) {
      Place? place;
      for (final item in places) {
        if (item.id == pin.placeId) {
          place = item;
          break;
        }
      }
      if (place == null) {
        continue;
      }
      final result = await checkPlaceReminder(
        place: place,
        pin: pin,
        notificationsProvider: notificationsProvider,
      );
      if (result.withinRadius) {
        return result;
      }
      bestMatch = result;
    }
    return bestMatch;
  }
}
