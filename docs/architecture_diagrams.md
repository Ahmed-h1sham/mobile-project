# LikeALocal Architecture Diagrams

## App Navigation Map
```mermaid
flowchart LR
  Splash["Splash"] --> Quiz["Travel Style Quiz"]
  Splash --> Login["Login"]
  Quiz --> Signup["Sign Up"]
  Login --> Explore["Explore Feed"]
  Signup --> Explore
  Explore --> Search["Search & Filters"]
  Explore --> Place["Place Detail"]
  Explore --> Map["Map View"]
  Explore --> Add["Add Place"]
  Explore --> Messages["Messages"]
  Explore --> Profile["Profile"]
  Map --> Pin["Map Pin Bottom Sheet"]
  Pin --> Place
  Place --> Reviews["Place Reviews"]
  Place --> Reminder["Location Reminder"]
  Messages --> Chat["Chat Screen"]
  Messages --> NewChat["New Chat"]
  Chat --> Privacy["Chat Schedule & Privacy"]
  Profile --> EditProfile["Edit Profile"]
  Profile --> Saved["Saved Places"]
  Profile --> Settings["Settings & Privacy"]
  Settings --> Premium["Premium Upgrade"]
  Explore --> AI["AI Local Guide"]
  Explore --> Notifications["Notifications"]
  Profile --> Super["Super User Achievement"]
```

## Firebase Data Model
```mermaid
flowchart TD
  Users["users"] --> Pins["pins"]
  Users --> Threads["chat_threads"]
  Users --> Notifications["notifications"]
  Users --> Preferences["ai_preferences"]
  Users --> Places["places"]
  Places --> Reviews["reviews"]
  Places --> Threads
  Threads --> Messages["chat_messages"]
  Places --> ReminderConfig["reminder_configs"]
```

## Provider and Service Dependency Map
```mermaid
flowchart LR
  Auth["AuthProvider"] --> Router["GoRouter Guards"]
  Profile["UserProfileProvider"] --> AI["AiGuideProvider"]
  Places["PlacesProvider"] --> Explore["Explore / Search / Place Detail"]
  Map["MapProvider"] --> MapUI["Map View"]
  Pins["PinsProvider"] --> Saved["Saved Places / Reminders"]
  Chat["ChatProvider"] --> Messaging["Messages / Chat"]
  Notifs["NotificationsProvider"] --> Inbox["Notifications"]
  Premium["PremiumProvider"] --> Pins
  Premium --> Chat
  Premium --> PremiumUI["Premium Upgrade"]
```
