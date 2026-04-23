import 'package:flutter/material.dart';

enum UserRole { tourist, local, superUser }

enum PlaceCategory { cafe, restaurant, viewpoint, market, culture, nightlife }

enum NotificationType { nearby, chat, achievement, review }

T _enumByName<T extends Enum>(List<T> values, String name) {
  return values.firstWhere((value) => value.name == name);
}

class ChatPrivacy {
  const ChatPrivacy({
    required this.allowMessages,
    required this.onlyFollowers,
    required this.vacationMode,
  });

  final bool allowMessages;
  final bool onlyFollowers;
  final bool vacationMode;

  ChatPrivacy copyWith({
    bool? allowMessages,
    bool? onlyFollowers,
    bool? vacationMode,
  }) {
    return ChatPrivacy(
      allowMessages: allowMessages ?? this.allowMessages,
      onlyFollowers: onlyFollowers ?? this.onlyFollowers,
      vacationMode: vacationMode ?? this.vacationMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'allowMessages': allowMessages,
      'onlyFollowers': onlyFollowers,
      'vacationMode': vacationMode,
    };
  }

  factory ChatPrivacy.fromJson(Map<String, dynamic> json) {
    return ChatPrivacy(
      allowMessages: json['allowMessages'] as bool? ?? true,
      onlyFollowers: json['onlyFollowers'] as bool? ?? false,
      vacationMode: json['vacationMode'] as bool? ?? false,
    );
  }
}

class ChatSchedule {
  const ChatSchedule({
    required this.startHour,
    required this.endHour,
    required this.activeDays,
  });

  final int startHour;
  final int endHour;
  final List<String> activeDays;

  ChatSchedule copyWith({
    int? startHour,
    int? endHour,
    List<String>? activeDays,
  }) {
    return ChatSchedule(
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      activeDays: activeDays ?? this.activeDays,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startHour': startHour,
      'endHour': endHour,
      'activeDays': activeDays,
    };
  }

  factory ChatSchedule.fromJson(Map<String, dynamic> json) {
    return ChatSchedule(
      startHour: json['startHour'] as int? ?? 9,
      endHour: json['endHour'] as int? ?? 21,
      activeDays: (json['activeDays'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class PremiumEntitlement {
  const PremiumEntitlement({
    required this.maxPins,
    required this.dailyMessages,
    required this.offlineMaps,
    required this.aiPriority,
    required this.isPremium,
  });

  final int maxPins;
  final int dailyMessages;
  final bool offlineMaps;
  final bool aiPriority;
  final bool isPremium;

  PremiumEntitlement copyWith({
    int? maxPins,
    int? dailyMessages,
    bool? offlineMaps,
    bool? aiPriority,
    bool? isPremium,
  }) {
    return PremiumEntitlement(
      maxPins: maxPins ?? this.maxPins,
      dailyMessages: dailyMessages ?? this.dailyMessages,
      offlineMaps: offlineMaps ?? this.offlineMaps,
      aiPriority: aiPriority ?? this.aiPriority,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maxPins': maxPins,
      'dailyMessages': dailyMessages,
      'offlineMaps': offlineMaps,
      'aiPriority': aiPriority,
      'isPremium': isPremium,
    };
  }

  factory PremiumEntitlement.fromJson(Map<String, dynamic> json) {
    return PremiumEntitlement(
      maxPins: json['maxPins'] as int? ?? 5,
      dailyMessages: json['dailyMessages'] as int? ?? 10,
      offlineMaps: json['offlineMaps'] as bool? ?? false,
      aiPriority: json['aiPriority'] as bool? ?? false,
      isPremium: json['isPremium'] as bool? ?? false,
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.homeCity,
    required this.bio,
    required this.travelPreferences,
    required this.role,
    required this.chatPrivacy,
    required this.chatSchedule,
    required this.premiumStatus,
    required this.contributionScore,
  });

  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final String homeCity;
  final String bio;
  final List<String> travelPreferences;
  final UserRole role;
  final ChatPrivacy chatPrivacy;
  final ChatSchedule chatSchedule;
  final String premiumStatus;
  final int contributionScore;

  bool get isSuperUser => role == UserRole.superUser;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    String? homeCity,
    String? bio,
    List<String>? travelPreferences,
    UserRole? role,
    ChatPrivacy? chatPrivacy,
    ChatSchedule? chatSchedule,
    String? premiumStatus,
    int? contributionScore,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      homeCity: homeCity ?? this.homeCity,
      bio: bio ?? this.bio,
      travelPreferences: travelPreferences ?? this.travelPreferences,
      role: role ?? this.role,
      chatPrivacy: chatPrivacy ?? this.chatPrivacy,
      chatSchedule: chatSchedule ?? this.chatSchedule,
      premiumStatus: premiumStatus ?? this.premiumStatus,
      contributionScore: contributionScore ?? this.contributionScore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'homeCity': homeCity,
      'bio': bio,
      'travelPreferences': travelPreferences,
      'role': role.name,
      'chatPrivacy': chatPrivacy.toJson(),
      'chatSchedule': chatSchedule.toJson(),
      'premiumStatus': premiumStatus,
      'contributionScore': contributionScore,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      homeCity: json['homeCity'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      travelPreferences: (json['travelPreferences'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      role: _enumByName(UserRole.values, json['role'] as String? ?? UserRole.tourist.name),
      chatPrivacy: ChatPrivacy.fromJson(
        (json['chatPrivacy'] as Map<String, dynamic>? ?? const {}),
      ),
      chatSchedule: ChatSchedule.fromJson(
        (json['chatSchedule'] as Map<String, dynamic>? ?? const {}),
      ),
      premiumStatus: json['premiumStatus'] as String? ?? 'free',
      contributionScore: json['contributionScore'] as int? ?? 0,
    );
  }
}

class Place {
  const Place({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.coordinates,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.mediaUrls,
    required this.tips,
    required this.recommendedDishes,
    required this.badges,
    required this.priceLevel,
    required this.isSponsored,
    required this.distanceKm,
  });

  final String id;
  final String ownerId;
  final String title;
  final String description;
  final PlaceCategory category;
  final List<String> tags;
  final Offset coordinates;
  final String address;
  final double rating;
  final int reviewCount;
  final List<String> mediaUrls;
  final List<String> tips;
  final List<String> recommendedDishes;
  final List<String> badges;
  final int priceLevel;
  final bool isSponsored;
  final double distanceKm;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'category': category.name,
      'tags': tags,
      'coordinates': {'dx': coordinates.dx, 'dy': coordinates.dy},
      'address': address,
      'rating': rating,
      'reviewCount': reviewCount,
      'mediaUrls': mediaUrls,
      'tips': tips,
      'recommendedDishes': recommendedDishes,
      'badges': badges,
      'priceLevel': priceLevel,
      'isSponsored': isSponsored,
      'distanceKm': distanceKm,
    };
  }

  factory Place.fromJson(Map<String, dynamic> json) {
    final coordinates = json['coordinates'] as Map<String, dynamic>? ?? const {};
    return Place(
      id: json['id'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: _enumByName(
        PlaceCategory.values,
        json['category'] as String? ?? PlaceCategory.cafe.name,
      ),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      coordinates: Offset(
        (coordinates['dx'] as num? ?? 0).toDouble(),
        (coordinates['dy'] as num? ?? 0).toDouble(),
      ),
      address: json['address'] as String? ?? '',
      rating: (json['rating'] as num? ?? 0).toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
      mediaUrls: (json['mediaUrls'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      tips: (json['tips'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      recommendedDishes:
          (json['recommendedDishes'] as List<dynamic>? ?? const [])
              .map((item) => item.toString())
              .toList(),
      badges: (json['badges'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      priceLevel: json['priceLevel'] as int? ?? 1,
      isSponsored: json['isSponsored'] as bool? ?? false,
      distanceKm: (json['distanceKm'] as num? ?? 0).toDouble(),
    );
  }
}

class Review {
  const Review({
    required this.id,
    required this.placeId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
    required this.helpfulCount,
  });

  final String id;
  final String placeId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int helpfulCount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'placeId': placeId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'helpfulCount': helpfulCount,
    };
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String? ?? '',
      placeId: json['placeId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      rating: (json['rating'] as num? ?? 0).toDouble(),
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      helpfulCount: json['helpfulCount'] as int? ?? 0,
    );
  }
}

class PinItem {
  const PinItem({
    required this.id,
    required this.userId,
    required this.placeId,
    required this.createdAt,
    required this.reminderRadius,
    required this.reminderEnabled,
  });

  final String id;
  final String userId;
  final String placeId;
  final DateTime createdAt;
  final double reminderRadius;
  final bool reminderEnabled;

  PinItem copyWith({
    String? id,
    String? userId,
    String? placeId,
    DateTime? createdAt,
    double? reminderRadius,
    bool? reminderEnabled,
  }) {
    return PinItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      placeId: placeId ?? this.placeId,
      createdAt: createdAt ?? this.createdAt,
      reminderRadius: reminderRadius ?? this.reminderRadius,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'placeId': placeId,
      'createdAt': createdAt.toIso8601String(),
      'reminderRadius': reminderRadius,
      'reminderEnabled': reminderEnabled,
    };
  }

  factory PinItem.fromJson(Map<String, dynamic> json) {
    return PinItem(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      placeId: json['placeId'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      reminderRadius: (json['reminderRadius'] as num? ?? 1).toDouble(),
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
    );
  }
}

class ChatThread {
  const ChatThread({
    required this.id,
    required this.placeId,
    required this.placeTitle,
    required this.participantIds,
    required this.participantName,
    required this.lastMessage,
    required this.lastUpdatedAt,
    required this.unreadCount,
  });

  final String id;
  final String placeId;
  final String placeTitle;
  final List<String> participantIds;
  final String participantName;
  final String lastMessage;
  final DateTime lastUpdatedAt;
  final int unreadCount;

  ChatThread copyWith({
    String? lastMessage,
    DateTime? lastUpdatedAt,
    int? unreadCount,
  }) {
    return ChatThread(
      id: id,
      placeId: placeId,
      placeTitle: placeTitle,
      participantIds: participantIds,
      participantName: participantName,
      lastMessage: lastMessage ?? this.lastMessage,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'placeId': placeId,
      'placeTitle': placeTitle,
      'participantIds': participantIds,
      'participantName': participantName,
      'lastMessage': lastMessage,
      'lastUpdatedAt': lastUpdatedAt.toIso8601String(),
      'unreadCount': unreadCount,
    };
  }

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    return ChatThread(
      id: json['id'] as String? ?? '',
      placeId: json['placeId'] as String? ?? '',
      placeTitle: json['placeTitle'] as String? ?? '',
      participantIds: (json['participantIds'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      participantName: json['participantName'] as String? ?? '',
      lastMessage: json['lastMessage'] as String? ?? '',
      lastUpdatedAt:
          DateTime.tryParse(json['lastUpdatedAt'] as String? ?? '') ?? DateTime.now(),
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.text,
    required this.attachmentUrl,
    required this.sentAt,
    required this.readBy,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String text;
  final String? attachmentUrl;
  final DateTime sentAt;
  final List<String> readBy;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'threadId': threadId,
      'senderId': senderId,
      'text': text,
      'attachmentUrl': attachmentUrl,
      'sentAt': sentAt.toIso8601String(),
      'readBy': readBy,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String? ?? '',
      threadId: json['threadId'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      text: json['text'] as String? ?? '',
      attachmentUrl: json['attachmentUrl'] as String?,
      sentAt: DateTime.tryParse(json['sentAt'] as String? ?? '') ?? DateTime.now(),
      readBy: (json['readBy'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class AiPreferenceProfile {
  const AiPreferenceProfile({
    required this.userId,
    required this.interests,
    required this.budget,
    required this.atmosphereTags,
    required this.recentSignals,
  });

  final String userId;
  final List<String> interests;
  final String budget;
  final List<String> atmosphereTags;
  final List<String> recentSignals;

  AiPreferenceProfile copyWith({
    String? userId,
    List<String>? interests,
    String? budget,
    List<String>? atmosphereTags,
    List<String>? recentSignals,
  }) {
    return AiPreferenceProfile(
      userId: userId ?? this.userId,
      interests: interests ?? this.interests,
      budget: budget ?? this.budget,
      atmosphereTags: atmosphereTags ?? this.atmosphereTags,
      recentSignals: recentSignals ?? this.recentSignals,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'interests': interests,
      'budget': budget,
      'atmosphereTags': atmosphereTags,
      'recentSignals': recentSignals,
    };
  }

  factory AiPreferenceProfile.fromJson(Map<String, dynamic> json) {
    return AiPreferenceProfile(
      userId: json['userId'] as String? ?? '',
      interests: (json['interests'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      budget: json['budget'] as String? ?? '',
      atmosphereTags: (json['atmosphereTags'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      recentSignals: (json['recentSignals'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.deepLink,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final String deepLink;
  final bool isRead;
  final DateTime createdAt;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      body: body,
      deepLink: deepLink,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'title': title,
      'body': body,
      'deepLink': deepLink,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      type: _enumByName(
        NotificationType.values,
        json['type'] as String? ?? NotificationType.nearby.name,
      ),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      deepLink: json['deepLink'] as String? ?? '/',
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
