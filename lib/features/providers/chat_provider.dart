import '../../core/data/mock_data.dart';
import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/app_services.dart';
import '../../core/services/firebase_service.dart';
import 'premium_provider.dart';

class ChatProvider extends AppChangeNotifier {
  ChatProvider(this._repository, this._firebaseService)
      : _threads = _repository.loadThreads(),
        _messages = _repository.loadMessages(),
        _messagesSentToday = _repository.loadMessagesSentToday(),
        super('ChatProvider');

  final AppRepository _repository;
  final FirebaseService _firebaseService;
  final List<ChatThread> _threads;
  final List<ChatMessage> _messages;
  int _messagesSentToday;

  List<ChatThread> get threads => [..._threads]
    ..sort((a, b) => b.lastUpdatedAt.compareTo(a.lastUpdatedAt));
  int get messagesSentToday => _messagesSentToday;

  List<ChatMessage> messagesForThread(String threadId) {
    return _messages.where((message) => message.threadId == threadId).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  ChatThread getThread(String threadId) =>
      _threads.firstWhere((thread) => thread.id == threadId);

  bool canSendMessage(PremiumProvider premiumProvider) {
    return _messagesSentToday < premiumProvider.entitlement.dailyMessages;
  }

  String? sendMessage({
    required String threadId,
    required String text,
    required PremiumProvider premiumProvider,
  }) {
    if (!canSendMessage(premiumProvider)) {
      return 'Daily free-tier chat limit reached. Upgrade to keep asking locals for tips.';
    }

    _messages.add(
      ChatMessage(
        id: 'm${_messages.length + 1}',
        threadId: threadId,
        senderId: MockData.currentUserId,
        text: text,
        attachmentUrl: null,
        sentAt: DateTime.now(),
        readBy: const [MockData.currentUserId],
      ),
    );

    final index = _threads.indexWhere((thread) => thread.id == threadId);
    if (index != -1) {
      _threads[index] = _threads[index].copyWith(
        lastMessage: text,
        lastUpdatedAt: DateTime.now(),
        unreadCount: 0,
      );
    }

    _messagesSentToday += 1;
    _persist();
    notifyChange('sent message in $threadId');
    return null;
  }

  void startConversation({
    required String participantName,
    required String placeId,
    required String placeTitle,
  }) {
    final id = 't${_threads.length + 1}';
    _threads.insert(
      0,
      ChatThread(
        id: id,
        placeId: placeId,
        placeTitle: placeTitle,
        participantIds: const [MockData.currentUserId, 'new'],
        participantName: participantName,
        lastMessage: 'Conversation started',
        lastUpdatedAt: DateTime.now(),
        unreadCount: 0,
      ),
    );
    _repository.saveThreads(_threads);
    _firebaseService.saveThreads(_threads);
    notifyChange('started conversation $id');
  }

  void _persist() {
    _repository.saveMessages(_messages);
    _repository.saveThreads(_threads);
    _repository.saveMessagesSentToday(_messagesSentToday);
    _firebaseService.saveMessages(_messages);
    _firebaseService.saveThreads(_threads);
  }
}
