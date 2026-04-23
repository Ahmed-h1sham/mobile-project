# LikeALocal Sequence Diagrams

## 1. Registration and Login
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Auth as Firebase Auth
  participant DB as Firestore

  User->>App: Sign up or log in
  App->>Auth: Create session / validate credentials
  Auth-->>App: Auth result
  App->>DB: Create or fetch user profile
  DB-->>App: Profile document
  App-->>User: Enter app shell or show error state
```

## 2. Explore and Near Me
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Places as PlacesProvider
  participant AI as AI Service
  participant Cache as Offline Cache

  User->>App: Open Explore
  App->>Places: Load nearby places
  Places->>AI: Request preference-aware ranking
  AI-->>Places: Ranked suggestions
  Places->>Cache: Persist feed snapshot
  Places-->>App: Feed cards and near-me suggestions
  App-->>User: Explore UI with fallback if offline
```

## 3. Add a Place
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Storage as Firebase Storage
  participant DB as Firestore

  User->>App: Submit place form
  App->>Storage: Upload media
  Storage-->>App: Media URLs
  App->>DB: Create place document
  DB-->>App: Saved place record
  App-->>User: Success screen and feed refresh
```

## 4. Chat Flow
```mermaid
sequenceDiagram
  participant Tourist
  participant App
  participant Privacy as Profile Rules
  participant DB as Firestore
  participant FCM as Notifications

  Tourist->>App: Start chat with contributor
  App->>Privacy: Check availability and privacy mode
  Privacy-->>App: Allowed or blocked
  App->>DB: Create thread / send message
  DB-->>App: Updated thread stream
  App->>FCM: Trigger chat alert
  FCM-->>Tourist: Push notification delivered
```

## 5. AI Recommendation and Chatbot
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Prefs as Preference Profile
  participant AI as External AI API

  User->>App: Ask for recommendations
  App->>Prefs: Read interests, budget, recent signals
  Prefs-->>App: Prompt context
  App->>AI: Send recommendation request
  AI-->>App: Travel plan response
  App->>Prefs: Append new preference signal
  App-->>User: Show conversational AI response
```

## 6. Notification and Geofence Reminder
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Reminder as Reminder Config
  participant Location as Location Service
  participant FCM as Notifications

  User->>App: Save location reminder
  App->>Reminder: Store place radius
  App->>Location: Check current position periodically
  Location-->>App: User enters reminder radius
  App->>FCM: Queue nearby alert
  FCM-->>User: Reminder notification
  User->>App: Open deep link to place detail
```

## 7. Super User Promotion
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Score as Contribution Score
  participant DB as Firestore
  participant FCM as Notifications

  User->>App: Add tips, reviews, chats
  App->>Score: Increase contribution score
  Score-->>App: Threshold reached
  App->>DB: Update role to super user
  App->>FCM: Send achievement alert
  App-->>User: Show perks and boosted visibility
```

## 8. Pin and Reminder Setup
```mermaid
sequenceDiagram
  participant User
  participant App
  participant Pins as PinsProvider
  participant Premium as Premium Rules

  User->>App: Tap Save on a place
  App->>Premium: Check plan limits
  Premium-->>App: Allowed or blocked
  App->>Pins: Store pin item
  User->>App: Configure reminder radius
  App->>Pins: Update reminder settings
  Pins-->>App: Saved pin state
  App-->>User: Place appears in saved list
```
