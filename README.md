# LikeALocal

LikeALocal is a Flutter mobile app prototype for helping tourists explore cities through local recommendations, hidden gems, direct contributor chat, AI guidance, saved places, reminders, and a premium upgrade path.

## What is implemented
- Feature-first Flutter structure with `Provider` state management
- `GoRouter` navigation with public/auth-protected flows
- 26-screen course-demo coverage across onboarding, explore, map, contribution, chat, AI, profile, notifications, reminders, and premium
- Persistent local models for places, reviews, messages, notifications, pins, profile state, and premium status
- Shared editorial UI system with warm terracotta styling and reusable cards/chips/buttons
- Architecture diagrams in [docs/architecture_diagrams.md](/C:/Users/ahmed/OneDrive/Desktop/flutter_application/docs/architecture_diagrams.md)
- Sequence diagrams in [docs/sequence_diagrams.md](/C:/Users/ahmed/OneDrive/Desktop/flutter_application/docs/sequence_diagrams.md)
- User story map in [docs/user_stories.md](/C:/Users/ahmed/OneDrive/Desktop/flutter_application/docs/user_stories.md)
- Firebase handoff notes in [docs/firebase_setup.md](/C:/Users/ahmed/OneDrive/Desktop/flutter_application/docs/firebase_setup.md)

## Current integration posture
- Core user data now persists locally through `shared_preferences`, so profiles, places, pins, chats, notifications, AI history, and premium state survive app restarts
- AI can call a real external API when launched with `--dart-define=OPENAI_API_KEY=...`; otherwise it falls back to local recommendations
- Real local media file selection is supported in the Add Place flow
- Local reminder checks can use device location and local notifications
- Firebase, cloud storage, and true push/geofence background delivery still need project-specific credentials and platform setup

## Run
```bash
flutter pub get
flutter run
```

## Optional real AI setup
```bash
flutter run --dart-define=OPENAI_API_KEY=your_key_here
```

## Suggested next steps
1. Add Firebase configuration files and replace the local repository with Firebase-backed repositories.
2. Wire local notifications/location packages into `LocationReminderScreen` and `NotificationsProvider`.
3. Add real media picking/upload plus Firestore-backed realtime chat.
