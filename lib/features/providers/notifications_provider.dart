import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';

class NotificationsProvider extends AppChangeNotifier {
  NotificationsProvider(this._repository, this._firebaseService)
      : _items = _repository.loadNotifications(),
        super('NotificationsProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  final List<AppNotification> _items;

  List<AppNotification> get items => [..._items]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  int get unreadCount => _items.where((item) => !item.isRead).length;

  void markAllRead() {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    _repository.saveNotifications(_items);
    _firebaseService.saveNotifications(_items);
    notifyChange('marked all read');
  }

  void markRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    _items[index] = _items[index].copyWith(isRead: true);
    _repository.saveNotifications(_items);
    _firebaseService.saveNotifications(_items);
    notifyChange('marked notification $id read');
  }

  void push(AppNotification item) {
    _items.insert(0, item);
    _repository.saveNotifications(_items);
    _firebaseService.saveNotifications(_items);
    notifyChange('pushed notification ${item.id}');
  }
}
