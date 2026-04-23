import 'package:flutter/material.dart';

import '../models/models.dart';

class MockData {
  static const currentUserId = 'u1';

  static const guestUser = AppUser(
    id: 'guest',
    name: 'Guest Explorer',
    email: 'guest@likealocal.app',
    avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43d?w=400',
    homeCity: 'Cairo',
    bio: 'Trying the city one hidden gem at a time.',
    travelPreferences: ['Hidden Gems', 'Foodie', 'Culture'],
    role: UserRole.tourist,
    chatPrivacy: ChatPrivacy(
      allowMessages: true,
      onlyFollowers: false,
      vacationMode: false,
    ),
    chatSchedule: ChatSchedule(
      startHour: 10,
      endHour: 22,
      activeDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    ),
    premiumStatus: 'free',
    contributionScore: 42,
  );

  static const user = AppUser(
    id: currentUserId,
    name: 'Maya Soliman',
    email: 'maya@likealocal.app',
    avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
    homeCity: 'Barcelona',
    bio: 'Cafe hunter, late-night walker, and collector of tiny local rituals.',
    travelPreferences: ['Foodie', 'Hidden Gems', 'Culture', 'Budget'],
    role: UserRole.superUser,
    chatPrivacy: ChatPrivacy(
      allowMessages: true,
      onlyFollowers: false,
      vacationMode: false,
    ),
    chatSchedule: ChatSchedule(
      startHour: 9,
      endHour: 21,
      activeDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sun'],
    ),
    premiumStatus: 'premium',
    contributionScore: 185,
  );

  static const preferences = AiPreferenceProfile(
    userId: currentUserId,
    interests: ['Foodie', 'Neighborhood Cafes', 'Sunset Views'],
    budget: '\$15-\$30',
    atmosphereTags: ['Cozy', 'Local', 'Story-rich'],
    recentSignals: ['saved beach cafe', 'liked handmade market', 'asked about tapas'],
  );

  static const entitlements = PremiumEntitlement(
    maxPins: 999,
    dailyMessages: 999,
    offlineMaps: true,
    aiPriority: true,
    isPremium: true,
  );

  static final places = <Place>[
    Place(
      id: 'p1',
      ownerId: 'u2',
      title: 'Sunset Steps Cafe',
      description:
          'A terracotta-toned hillside cafe where locals stay for slow coffee, sea breeze, and the kind of sunset that makes dinner plans late.',
      category: PlaceCategory.cafe,
      tags: ['Hidden Gem', 'Sea View', 'Coffee'],
      coordinates: const Offset(41.3851, 2.1734),
      address: 'El Born, Barcelona',
      rating: 4.8,
      reviewCount: 132,
      mediaUrls: const [
        'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=1200',
      ],
      tips: const [
        'Ask for the orange-zest cortado.',
        'Best table is the narrow balcony edge around 6:45 PM.',
      ],
      recommendedDishes: const ['Citrus olive cake', 'Orange-zest cortado'],
      badges: const ['Hidden Gem', 'Local Favorite'],
      priceLevel: 2,
      isSponsored: false,
      distanceKm: 0.7,
    ),
    Place(
      id: 'p2',
      ownerId: 'u3',
      title: 'Mercat de les Flors Alley',
      description:
          'A side-street market corridor full of ceramic stalls, flower carts, and tiny sandwich counters that never make the guidebooks.',
      category: PlaceCategory.market,
      tags: ['Markets', 'Crafts', 'Budget'],
      coordinates: const Offset(41.3752, 2.1602),
      address: 'Poble-sec, Barcelona',
      rating: 4.6,
      reviewCount: 89,
      mediaUrls: const [
        'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=1200',
      ],
      tips: const [
        'Go before noon for the freshest flowers.',
        'There is a family-run bocadillo spot halfway down the alley.',
      ],
      recommendedDishes: const ['Jamón bocadillo', 'Fresh peach juice'],
      badges: const ['Budget Find'],
      priceLevel: 1,
      isSponsored: false,
      distanceKm: 1.8,
    ),
    Place(
      id: 'p3',
      ownerId: 'u4',
      title: 'Mirador Azul',
      description:
          'A viewpoint locals use for long conversations, late snacks, and watching the city turn gold from the hills.',
      category: PlaceCategory.viewpoint,
      tags: ['Sunset', 'Scenic', 'Night Walk'],
      coordinates: const Offset(41.4036, 2.1744),
      address: 'Gracia Heights, Barcelona',
      rating: 4.9,
      reviewCount: 220,
      mediaUrls: const [
        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=1200',
      ],
      tips: const [
        'Bring snacks and a jacket after 8 PM.',
        'Take the upper staircase for a quieter bench.',
      ],
      recommendedDishes: const ['Street olives', 'Sparkling lemonade'],
      badges: const ['Top Rated', 'Local Choice'],
      priceLevel: 1,
      isSponsored: false,
      distanceKm: 2.6,
    ),
    Place(
      id: 'p4',
      ownerId: 'u5',
      title: 'Casa Naranja',
      description:
          'A tiny restaurant with handwritten menus, glowing pendant lamps, and the kind of rice dishes that make locals defend their neighborhood.',
      category: PlaceCategory.restaurant,
      tags: ['Dinner', 'Warm Lighting', 'Local Kitchen'],
      coordinates: const Offset(41.3927, 2.1649),
      address: 'Sant Antoni, Barcelona',
      rating: 4.7,
      reviewCount: 176,
      mediaUrls: const [
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200',
      ],
      tips: const [
        'Book after 8 PM for the liveliest atmosphere.',
        'Order the smoked pepper rice for the full effect.',
      ],
      recommendedDishes: const ['Smoked pepper rice', 'Burnt cheesecake'],
      badges: const ['Trending Nearby'],
      priceLevel: 3,
      isSponsored: true,
      distanceKm: 1.1,
    ),
  ];

  static final reviews = <Review>[
    Review(
      id: 'r1',
      placeId: 'p1',
      userId: currentUserId,
      userName: 'Maya Soliman',
      rating: 5,
      comment: 'The balcony table alone is worth the walk. Felt like I found the city\'s secret living room.',
      createdAt: DateTime(2026, 4, 14),
      updatedAt: DateTime(2026, 4, 14),
      helpfulCount: 14,
    ),
    Review(
      id: 'r2',
      placeId: 'p1',
      userId: 'u8',
      userName: 'Elena',
      rating: 4.5,
      comment: 'Beautiful at golden hour and the cake was excellent.',
      createdAt: DateTime(2026, 4, 11),
      updatedAt: DateTime(2026, 4, 11),
      helpfulCount: 9,
    ),
    Review(
      id: 'r3',
      placeId: 'p3',
      userId: 'u9',
      userName: 'Rami',
      rating: 5,
      comment: 'Perfect stop before dinner. Very local crowd and no tourist noise.',
      createdAt: DateTime(2026, 4, 8),
      updatedAt: DateTime(2026, 4, 8),
      helpfulCount: 7,
    ),
  ];

  static final pins = <PinItem>[
    PinItem(
      id: 'pin1',
      userId: currentUserId,
      placeId: 'p1',
      createdAt: DateTime(2026, 4, 10),
      reminderRadius: 1.0,
      reminderEnabled: true,
    ),
    PinItem(
      id: 'pin2',
      userId: currentUserId,
      placeId: 'p3',
      createdAt: DateTime(2026, 4, 13),
      reminderRadius: 1.5,
      reminderEnabled: false,
    ),
  ];

  static final chatThreads = <ChatThread>[
    ChatThread(
      id: 't1',
      placeId: 'p1',
      placeTitle: 'Sunset Steps Cafe',
      participantIds: const ['u1', 'u2'],
      participantName: 'Lina Costa',
      lastMessage: 'Try the orange-zest cortado if you go after 6.',
      lastUpdatedAt: DateTime(2026, 4, 20, 18, 45),
      unreadCount: 2,
    ),
    ChatThread(
      id: 't2',
      placeId: 'p4',
      placeTitle: 'Casa Naranja',
      participantIds: const ['u1', 'u5'],
      participantName: 'Toni Vidal',
      lastMessage: 'Happy to share the quietest dinner time.',
      lastUpdatedAt: DateTime(2026, 4, 19, 14, 12),
      unreadCount: 0,
    ),
  ];

  static final chatMessages = <ChatMessage>[
    ChatMessage(
      id: 'm1',
      threadId: 't1',
      senderId: 'u2',
      text: 'If you go after 6, ask for the corner seat near the balcony.',
      attachmentUrl: null,
      sentAt: DateTime(2026, 4, 20, 18, 20),
      readBy: const ['u2', 'u1'],
    ),
    ChatMessage(
      id: 'm2',
      threadId: 't1',
      senderId: 'u1',
      text: 'That sounds perfect. Any dessert you would skip dinner for?',
      attachmentUrl: null,
      sentAt: DateTime(2026, 4, 20, 18, 30),
      readBy: const ['u1'],
    ),
    ChatMessage(
      id: 'm3',
      threadId: 't1',
      senderId: 'u2',
      text: 'The orange-zest cortado and olive cake combo is the move.',
      attachmentUrl: null,
      sentAt: DateTime(2026, 4, 20, 18, 45),
      readBy: const ['u2'],
    ),
  ];

  static final notifications = <AppNotification>[
    AppNotification(
      id: 'n1',
      userId: currentUserId,
      type: NotificationType.nearby,
      title: 'Nearby hidden gem',
      body: 'Sunset Steps Cafe is 7 minutes away from you.',
      deepLink: '/place/p1',
      isRead: false,
      createdAt: DateTime(2026, 4, 21, 17, 40),
    ),
    AppNotification(
      id: 'n2',
      userId: currentUserId,
      type: NotificationType.chat,
      title: 'New local tip from Lina',
      body: 'Try the orange-zest cortado after 6 PM.',
      deepLink: '/chat/t1',
      isRead: false,
      createdAt: DateTime(2026, 4, 21, 18, 02),
    ),
    AppNotification(
      id: 'n3',
      userId: currentUserId,
      type: NotificationType.achievement,
      title: 'Super User unlocked',
      body: 'Your community score just unlocked boosted visibility.',
      deepLink: '/super-user',
      isRead: true,
      createdAt: DateTime(2026, 4, 18, 9, 10),
    ),
  ];

  static const aiSeedReplies = <String>[
    'You seem to like warm, story-rich spaces. I would start with Sunset Steps Cafe, then walk to Mirador Azul for the evening view.',
    'For a budget-friendly local route, try the flower alley market in the morning and Casa Naranja only if you want a fuller dinner splurge.',
    'Based on your saved places, your style leans intimate, scenic, and very local. I would avoid the busiest tourist strips tonight.',
  ];
}
