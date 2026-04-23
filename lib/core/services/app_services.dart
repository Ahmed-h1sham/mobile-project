import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import 'ai_client.dart';
import 'firebase_service.dart';
import 'location_service.dart';
import 'notification_service.dart';

class AppConfig {
  const AppConfig({
    required this.openAiApiKey,
    required this.openAiModel,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      openAiApiKey: String.fromEnvironment('OPENAI_API_KEY'),
      openAiModel: String.fromEnvironment(
        'OPENAI_MODEL',
        defaultValue: 'gpt-4o-mini',
      ),
    );
  }

  final String openAiApiKey;
  final String openAiModel;

  bool get hasOpenAi => openAiApiKey.isNotEmpty;
}

class AppRepository {
  AppRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _currentUserKey = 'current_user';
  static const _profileKey = 'profile';
  static const _selectedTravelStylesKey = 'selected_travel_styles';
  static const _placesKey = 'places';
  static const _reviewsKey = 'reviews';
  static const _pinsKey = 'pins';
  static const _chatThreadsKey = 'chat_threads';
  static const _chatMessagesKey = 'chat_messages';
  static const _messagesSentTodayKey = 'messages_sent_today';
  static const _notificationsKey = 'notifications';
  static const _aiConversationKey = 'ai_conversation';
  static const _aiProfileKey = 'ai_profile';
  static const _premiumKey = 'premium_entitlement';
  static const _activePlaceIdKey = 'active_place_id';
  static const _nearMeEnabledKey = 'near_me_enabled';

  T? _readObject<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  void _writeObject(String key, Map<String, dynamic> value) {
    _prefs.setString(key, jsonEncode(value));
  }

  List<T> _readList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void _writeList(
    String key,
    List<Map<String, dynamic>> values,
  ) {
    _prefs.setString(key, jsonEncode(values));
  }

  AppUser? loadCurrentUser() {
    return _readObject(_currentUserKey, AppUser.fromJson);
  }

  void saveCurrentUser(AppUser? user) {
    if (user == null) {
      _prefs.remove(_currentUserKey);
      return;
    }
    _writeObject(_currentUserKey, user.toJson());
  }

  AppUser loadProfile() {
    return _readObject(_profileKey, AppUser.fromJson) ?? MockData.user;
  }

  void saveProfile(AppUser profile) {
    _writeObject(_profileKey, profile.toJson());
  }

  List<String> loadSelectedTravelStyles() {
    final raw = _prefs.getStringList(_selectedTravelStylesKey);
    if (raw == null || raw.isEmpty) {
      return [...MockData.user.travelPreferences];
    }
    return raw;
  }

  void saveSelectedTravelStyles(List<String> styles) {
    _prefs.setStringList(_selectedTravelStylesKey, styles);
  }

  List<Place> loadPlaces() {
    final stored = _readList(_placesKey, Place.fromJson);
    return stored.isEmpty ? [...MockData.places] : stored;
  }

  void savePlaces(List<Place> places) {
    _writeList(_placesKey, places.map((item) => item.toJson()).toList());
  }

  List<Review> loadReviews() {
    final stored = _readList(_reviewsKey, Review.fromJson);
    return stored.isEmpty ? [...MockData.reviews] : stored;
  }

  void saveReviews(List<Review> reviews) {
    _writeList(_reviewsKey, reviews.map((item) => item.toJson()).toList());
  }

  List<PinItem> loadPins() {
    final stored = _readList(_pinsKey, PinItem.fromJson);
    return stored.isEmpty ? [...MockData.pins] : stored;
  }

  void savePins(List<PinItem> pins) {
    _writeList(_pinsKey, pins.map((item) => item.toJson()).toList());
  }

  List<ChatThread> loadThreads() {
    final stored = _readList(_chatThreadsKey, ChatThread.fromJson);
    return stored.isEmpty ? [...MockData.chatThreads] : stored;
  }

  void saveThreads(List<ChatThread> threads) {
    _writeList(_chatThreadsKey, threads.map((item) => item.toJson()).toList());
  }

  List<ChatMessage> loadMessages() {
    final stored = _readList(_chatMessagesKey, ChatMessage.fromJson);
    return stored.isEmpty ? [...MockData.chatMessages] : stored;
  }

  void saveMessages(List<ChatMessage> messages) {
    _writeList(
      _chatMessagesKey,
      messages.map((item) => item.toJson()).toList(),
    );
  }

  int loadMessagesSentToday() {
    return _prefs.getInt(_messagesSentTodayKey) ?? 4;
  }

  void saveMessagesSentToday(int count) {
    _prefs.setInt(_messagesSentTodayKey, count);
  }

  List<AppNotification> loadNotifications() {
    final stored = _readList(_notificationsKey, AppNotification.fromJson);
    return stored.isEmpty ? [...MockData.notifications] : stored;
  }

  void saveNotifications(List<AppNotification> items) {
    _writeList(
      _notificationsKey,
      items.map((item) => item.toJson()).toList(),
    );
  }

  AiPreferenceProfile loadAiProfile() {
    return _readObject(_aiProfileKey, AiPreferenceProfile.fromJson) ??
        MockData.preferences;
  }

  void saveAiProfile(AiPreferenceProfile profile) {
    _writeObject(_aiProfileKey, profile.toJson());
  }

  List<String> loadAiConversation() {
    final raw = _prefs.getStringList(_aiConversationKey);
    if (raw == null || raw.isEmpty) {
      return [
        'AI Guide: Tell me your mood, budget, or neighborhood and I will build a local plan for you.',
      ];
    }
    return raw;
  }

  void saveAiConversation(List<String> conversation) {
    _prefs.setStringList(_aiConversationKey, conversation);
  }

  PremiumEntitlement loadPremiumEntitlement() {
    return _readObject(_premiumKey, PremiumEntitlement.fromJson) ??
        MockData.entitlements;
  }

  void savePremiumEntitlement(PremiumEntitlement entitlement) {
    _writeObject(_premiumKey, entitlement.toJson());
  }

  String loadActivePlaceId() {
    return _prefs.getString(_activePlaceIdKey) ?? MockData.places.first.id;
  }

  void saveActivePlaceId(String placeId) {
    _prefs.setString(_activePlaceIdKey, placeId);
  }

  bool loadNearMeEnabled() {
    return _prefs.getBool(_nearMeEnabledKey) ?? true;
  }

  void saveNearMeEnabled(bool enabled) {
    _prefs.setBool(_nearMeEnabledKey, enabled);
  }
}

class AppServices {
  AppServices({
    required this.config,
    required this.repository,
    required this.aiClient,
    required this.firebaseService,
    required this.locationService,
    required this.notificationService,
  });

  final AppConfig config;
  final AppRepository repository;
  final AiClient aiClient;
  final FirebaseService firebaseService;
  final LocationService locationService;
  final NotificationService notificationService;

  static Future<AppServices> bootstrap({
    bool initializePlatformServices = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final config = AppConfig.fromEnvironment();
    final notificationService = NotificationService();
    final firebaseService = FirebaseService(
      FirebaseRuntimeConfig.fromEnvironment(),
    );
    if (initializePlatformServices) {
      await notificationService.initialize();
      await firebaseService.initialize();
    }
    return AppServices(
      config: config,
      repository: AppRepository(prefs),
      aiClient: AiClient(
        apiKey: config.openAiApiKey,
        model: config.openAiModel,
      ),
      firebaseService: firebaseService,
      locationService: LocationService(),
      notificationService: notificationService,
    );
  }
}
