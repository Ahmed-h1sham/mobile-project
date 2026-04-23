# Firebase Setup Notes

This project is structured so local persistence works immediately, while Firebase can be layered in once project credentials are available.

## What still requires Firebase project credentials
- Firebase Auth
- Cloud Firestore
- Firebase Storage
- Firebase Cloud Messaging

## What you need to add
1. Create a Firebase project.
2. Register Android and iOS apps.
3. Run FlutterFire CLI to generate platform config and `firebase_options.dart`.
4. Add the generated files to this project.
5. Replace `AppRepository` local persistence calls with Firebase-backed repository methods.

## Suggested mapping
- `current_user` / `profile` -> `users` collection
- `places` -> `places` collection
- `reviews` -> `reviews` subcollection or top-level collection
- `chat_threads` / `chat_messages` -> `threads` and `messages`
- `pins` -> `pins`
- `notifications` -> `notifications`

## Current state
- The app already persists locally and is demo-ready.
- AI can already use a real API key through `--dart-define=OPENAI_API_KEY=...`.
- Firebase remains the only major live-service blocker because the project credentials are not in this workspace.
