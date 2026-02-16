# 🧠 Syndrok App - Comprehensive Context Plan

**Application:** Syndrok - Mental Health & Wellness Mobile App  
**Platform:** Flutter (iOS, Android, Web)  
**Development Language:** Dart  
**State Management:** Flutter Riverpod  
**Routing:** GoRouter  
**API Communication:** Dio + REST API  
**Database/Storage:** Secure Storage (Flutter Secure Storage), SharedPreferences, User-scoped Storage  
**Real-time Communication:** WebSocket, Server-Sent Events (SSE), WebRTC  

---

## 📋 Table of Contents
1. [Project Overview](#project-overview)
2. [Core Architecture](#core-architecture)
3. [Feature Modules](#feature-modules)
4. [Data Layer](#data-layer)
5. [Networking & API](#networking--api)
6. [Authentication & Security](#authentication--security)
7. [State Management](#state-management)
8. [Navigation Structure](#navigation-structure)
9. [UI/UX & Theming](#uiux--theming)
10. [Key Dependencies](#key-dependencies)
11. [Project Structure](#project-structure)

---

## 🎯 Project Overview

**Purpose:** Syndrok is a comprehensive mental health and wellness application designed to help users:
- Track and monitor their emotional state through mood check-ins
- Practice mindfulness through guided breathing exercises
- Express themselves through voice and text journaling ("OpenUp/Vent" feature)
- Chat with an AI assistant for mental health support
- Receive affirmations and coping strategies
- Monitor mood trends and emotional patterns
- Manage their profile and preferences

**Target Users:** Individuals seeking mental health support, mood tracking, and wellness practices

**Key Philosophy:** 
- Privacy-first design
- User empowerment through self-reflection
- Accessibility and ease of use
- Non-judgmental support

---

## 🏗️ Core Architecture

### Layered Architecture
```
Presentation Layer (UI)
    ↓
State Management Layer (Riverpod Providers)
    ↓
Data/Repository Layer
    ↓
Network Layer (Dio)
    ↓
Local Storage Layer
    ↓
Backend API / External Services
```

### Design Patterns Used
1. **Provider Pattern** - Via Flutter Riverpod for state management
2. **Repository Pattern** - Abstraction between data sources and business logic
3. **MVVM-like** - Controllers (Notifiers) manage state
4. **Dependency Injection** - Through Riverpod providers
5. **Error Mapping** - Centralized error handling via `ErrorMapper`

---

## 🎨 Feature Modules

### 1. **Authentication** (`features/auth/`)
**Purpose:** User registration, login, session management, token refresh

**Components:**
- `LoginScreen` - Email/password login
- `SignupScreen` - New user registration with Google Sign-In support
- `AuthController` - Async notifier managing login/signup operations
- `AuthBootstrap` - Session restoration on app launch
- `SessionInvalidator` - Handle session expiration (401 errors)
- `TokenRefresher` - Auto-refresh tokens before expiration

**Key Features:**
- Email/password authentication
- Google Sign-In integration
- JWT token management (access + refresh tokens)
- Secure token storage
- Session restoration on app restart
- Automatic token refresh

**Data Models:**
- `LoginRequest`, `SignupRequest`
- `AuthResponse` (access_token, refresh_token, expires_in)
- `RefreshRequest`

**Auth State Enum:**
```dart
enum AuthStatus { 
  unknown,          // App booting
  unauthenticated,  // Logged out
  authenticated     // Logged in
}
```

---

### 2. **Mood Tracking** (`features/mood/`)
**Purpose:** Track emotional states, view history, identify patterns

**Screens:**
- `MoodCheckinScreen` - Quick mood check-in with optional note
- `MoodHistoryScreen` - Calendar view of past mood entries
- `MoodInsightsScreen` - Analytics and trends (weekly, monthly, yearly)

**Components:**
- `MoodController` - Manages mood entries (create, fetch, local cache)
- `MoodCalendar` - Interactive calendar showing mood distribution
- `EmotionalFlowChart` - Line chart visualization using `fl_chart`
- `EmotionalBreakdownSection` - Pie chart showing mood percentages
- `WeeklyTrendsSection` - Weekly mood statistics

**Mood States:**
```dart
const moodConfigs = [
  'Heavy'      (icon: cloud, color: #4A5A8A)      // overwhelmed
  'Okay'       (icon: satisfied, color: #2D8B7A)  // balanced
  'Anxious'    (icon: bolt, color: #D97536)       // restless
  'Calm'       (icon: water_drop, color: #4A7BA7) // peaceful
  'Lonely'     (icon: cloud_outlined, color: #7B68A6) // seeking connection
]
```

**Data Models:**
- `MoodEntry` - timestamp, mood value, optional note, linked thread ID
- `WeeklyMoodData` - points[], changePercentage, dominantMood
- `MoodBreakdown` - distribution (map), totalEntries

**Features:**
- Quick mood logging (single tap)
- Optional journaling notes with mood
- Local caching with syncing to backend
- Calendar heatmap visualization
- Trend analysis (weekly/monthly/yearly)
- Link mood entries to chat threads for context

---

### 3. **Breathing Exercises** (`features/breath/`)
**Purpose:** Guided breathing for anxiety/stress relief

**Screens:**
- `BreathScreen` - Interactive breathing animation with sound options

**Components:**
- `BreathController` - Manages breathing phases (inhale/exhale)
- `BreathingBlobPainter` - Custom painter for animated breathing blob
- `BreathingCurvePainter` - Wave animation painter

**Features:**
- 5-second inhale / 5-second exhale cycles
- Customizable sound options (rain, forest, piano, silence)
- Pause/resume functionality
- Visual feedback via animated blob
- Session timer
- AudioPlayers integration for ambient sounds

**Breathing Phases:**
```dart
enum BreathPhase { inhale, exhale, idle }
```

---

### 4. **AI Chat Assistant** (`features/chat/`)
**Purpose:** Conversational AI support for mental health discussions

**Screens:**
- `ThreadsListScreen` - List of all chat conversations
- `ChatScreen` - Individual chat thread with messages
- `FeedbackScreen` - Rate/feedback on specific chat responses

**Components:**
- `ChatController` - Message history, sending, streaming
- `ChatRepository` - Fetch threads, get thread details, delete threads
- `ChatSendRepository` - Initiate streaming, send messages
- `ChatStreamService` - SSE (Server-Sent Events) stream listening

**Key Features:**
- Thread-based conversations
- SSE streaming for real-time responses
- Message history per thread
- Feedback system (helpful/not helpful)
- Delete conversation threads
- Link mood entries to conversations

**Data Models:**
- `ChatThread` - id, threadId, title, preview, messageCount, lastMessageAt
- `ChatMessage` - role (user/assistant), content, timestamp
- `FullThread` - complete thread with message history
- `StreamInitResponse` - threadId, itemId, streamToken
- `ChatFeedbackRequest` - rating, feedback text

---

### 5. **Voice Chat (Real-time)** (`features/voice/`)
**Purpose:** Real-time voice conversation with AI

**Screens:**
- `VoiceChatScreen` - Live voice conversation interface

**Components:**
- `VoiceSession` - WebRTC peer connection management
- `ParticleBlobPainter` - Interactive 3D sphere visualization

**Features:**
- WebRTC peer-to-peer connection
- Microphone streaming
- Real-time AI speech synthesis
- Visual feedback (particle blob animation)
- AI speaking detection

**Technology:**
- `flutter_webrtc` for P2P connections
- Custom audio streaming
- Real-time detection of AI speech

---

### 6. **Journaling/Venting** (`features/OpenUp/` - "Vent")
**Purpose:** Voice/text journaling for emotional release

**Screens:**
- `VentScreen` - Record voice journals, see history

**Components:**
- `VentController` - Manage recording state, playback
- `RecordingSheet` - Bottom sheet for recording controls
- `RecordingWaveform` - Animated waveform during recording
- `LetGoAnimation` - "Burn" animation effect after recording

**Features:**
- Voice recording with waveform visualization
- Burn/release animation (symbolic letting go)
- Playback of recorded entries
- Local file management
- Optional transcription support (future)

**Libraries:**
- `record` - Audio recording
- `just_audio` - Playback
- `path_provider` - File storage

---

### 7. **User Profile** (`features/profile/`)
**Purpose:** User personal information and preferences

**Screens:**
- `ProfileScreen` - Edit profile information

**Components:**
- `ProfileController` - Fetch and update user data
- `ProfileRepository` - API calls for profile operations

**User Profile Fields:**
- `fullName` (required)
- `email`
- `age`, `heightCm`, `weightKg`
- `gender`, `goal`, `profession`
- `country`, `bio`
- `plan` (subscription tier)
- `darkMode` (theme preference)
- `language` (i18n setting)
- `emailNotifications` (push settings)

**Features:**
- Edit personal information
- Update preferences
- Delete account/all data (with confirmation)
- Profile picture (avatar with initials)

---

### 8. **Settings & Feedback** (`features/settings/`)
**Purpose:** App settings, feedback, notifications

**Screens:**
- `SettingsScreen` - General app settings
- `FeedbackScreen` - Submit app feedback

**Components:**
- `SettingsController` - Manage theme, notifications, language
- `FeedbackFormController` - Feedback submission
- `ThemeModeNotifier` - Toggle dark/light theme

**Features:**
- Theme switching (dark/light)
- Notification preferences
- Language selection (i18n ready)
- Feedback submission
- Logout functionality
- Account deletion

**App Feedback Model:**
```dart
class AppFeedbackRequest {
  String type;       // "bug", "feature_request", "general"
  String title;
  String description;
  String? pageUrl;
  String? userAgent;
}
```

---

### 9. **Home Screen** (`features/home/`)
**Purpose:** Dashboard showing mood, affirmations, quick access to features

**Components:**
- `HomeScreen` - Main dashboard
- `_Header` - User greeting, navigation icons
- `_CurrentMoodCard` - Display latest mood entry
- `_AffirmationCard` - Personalized affirmation
- `_QuickReliefGrid` - Fast access to features

**Features Shown:**
- Latest mood status with ability to quick-check-in
- Personalized affirmation based on mood + name
- Quick access buttons to:
  - 🫁 Breathing exercises
  - 💬 Chat with AI
  - 🎙️ Voice call
  - 📝 Journal/Vent
  - 🧩 Mood history
- Profile access
- Notification icon
- Time-based greeting

---

## 💾 Data Layer

### Repositories
1. **AuthRepository** - Login, signup, token refresh, logout
2. **MoodRepository** - Save/fetch mood entries
3. **ChatRepository** - Fetch threads, get thread details, delete threads
4. **ChatSendRepository** - Send messages, initiate streaming
5. **VoiceRepository** - Create voice session
6. **ProfileRepository** - Get/update profile, delete account, send feedback

### Storage
1. **TokenStorage** - Secure storage for JWT tokens
   - Methods: `getAccessToken()`, `getRefreshToken()`, `setTokens()`, `clearTokens()`

2. **UserScopedStorage** - User-specific data storage (moods, etc.)
   - Isolates data per logged-in user

3. **SharedPreferences** - App preferences
   - Theme mode, language, push settings

---

## 🔌 Networking & API

### Base Configuration
```dart
class AppConfig {
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  // Android emulator: 10.0.2.2
  // iOS simulator: localhost
  // Real device: machine IP or cloud URL
}
```

### Dio Configuration
**Two Dio instances:**
1. **API Dio** - For authenticated API calls
   - Timeout: 60s connect, 90s receive
   - Includes auth interceptor
   
2. **Auth Dio** - For login/signup
   - Timeout: 30s connect, 30s receive
   - No auth interceptor

### Interceptors
- **AuthInterceptor** - Adds JWT to headers, handles 401 refresh
- **ErrorMapper** - Centralizes error handling

### API Endpoints (Inferred)
```
POST   /auth/login              - Login with email/password
POST   /auth/signup             - Register new account
POST   /auth/refresh            - Refresh access token
POST   /auth/logout             - Logout

GET    /profile                 - Get user profile
PUT    /profile                 - Update profile
DELETE /account                 - Delete account & data

POST   /mood                    - Create mood entry
GET    /mood                    - Fetch mood entries

GET    /chat/threads            - List chat threads
GET    /chat/threads/:threadId  - Get full thread
DELETE /chat/threads/:threadId  - Delete thread
POST   /chat/:threadId/stream-init - Start message stream
POST   /chat/feedback           - Submit chat feedback

POST   /voice/session           - Create voice session

POST   /feedback                - Submit app feedback
```

### Error Handling
```dart
class AppException { }
├── NetworkException
├── UnauthorizedException      // 401
├── ServerException             // 500, 502
├── ConnectionException         // Timeout, offline
└── UnknownException
```

---

## 🔐 Authentication & Security

### Token Management
1. **JWT Tokens**
   - Access token (short-lived) - Used for API calls
   - Refresh token (long-lived) - Used to get new access token
   - Decoded JWT payload includes `sub` (userId)

2. **Storage**
   - Tokens stored in `FlutterSecureStorage` (encrypted)
   - Not stored in SharedPreferences (insecure)

3. **Automatic Refresh**
   - `TokenRefresher` monitors token expiration
   - Automatically refreshes before expiration
   - Triggers session invalidation on refresh failure

### Session Management
1. **On Launch:**
   - `AuthBootstrap.tryRestoreSession()` attempts to restore from refresh token
   - Updates `authStatusProvider` accordingly

2. **On 401 Error:**
   - `SessionInvalidator.invalidate()` logs out user
   - Clears tokens and redirects to login

3. **User ID Extraction:**
   - `AuthSession.userId()` extracts from JWT `sub` claim
   - Cached for performance

---

## 🎯 State Management

### Riverpod Providers Architecture

#### Core Providers
```dart
// Authentication
final authStatusProvider = NotifierProvider<AuthStatusNotifier, AuthStatus>
final authControllerProvider = AsyncNotifierProvider<AuthController, void>
final authRepositoryProvider = Provider<AuthRepository>

// Networking
final dioProvider = Provider<Dio>

// Theme
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>

// Storage
final sessionInvalidatorProvider = Provider<SessionInvalidator>
```

#### Feature-Specific Providers

**Mood:**
```dart
final moodRepositoryProvider = Provider<MoodRepository>
final moodControllerProvider = AsyncNotifierProvider<MoodController, List<MoodEntry>>
final moodInsightsStateProvider = StateNotifierProvider<MoodInsightsNotifier, MoodInsightsState>
```

**Chat:**
```dart
final chatRepositoryProvider = Provider<ChatRepository>
final chatSendRepositoryProvider = Provider<ChatSendRepository>
final chatControllerProvider = NotifierProvider<ChatController, List<ChatMessage>>
```

**Profile:**
```dart
final profileRepositoryProvider = Provider<ProfileRepository>
final profileProvider = AsyncNotifierProvider<ProfileController, UserProfile>
```

**Voice:**
```dart
final voiceRepositoryProvider = Provider<VoiceRepository>
final voiceSessionProvider = Provider<VoiceSession>
```

### State Types
- **Provider** - Immutable, read-only
- **NotifierProvider** - Stateful, manually notified
- **AsyncNotifierProvider** - For async operations (loading/error/data)
- **StateNotifierProvider** - Mutable state with copy-with pattern
- **FamilyModifier** - Parameterized providers

---

## 🧭 Navigation Structure

### Router Structure (GoRouter)

```
Root Routes
├── / (Splash Screen)
├── /login (Login Screen)
├── /signup (Signup Screen)
│
├── Shell Routes (with Bottom Navigation) [authenticated only]
│   ├── /home (Home Screen)
│   ├── /mood/history (Mood History)
│   └── /settings (Settings)
│
└── Standalone Routes (no bottom nav)
    ├── /home/profile (Profile Screen)
    ├── /home/voice (Voice Chat)
    ├── /home/breath (Breathing)
    ├── /home/mood-checkin (Mood Check-in)
    ├── /home/openup (Journaling/Vent)
    ├── /home/threads (Chat Threads List)
    ├── /settings/feedback (Feedback Form)
    └── /chat/:threadId (Chat Screen)
```

### Navigation Rules
1. **Splash** (`unknown` auth status) - Force user to splash
2. **Unauthenticated** - Redirect to login
3. **Authenticated** - Redirect to home

### Bottom Navigation
- Shown only on Shell Routes (3 main tabs)
  - Tab 0: Home
  - Tab 1: Mood History
  - Tab 2: Settings
- Animated bubble effect on active tab
- Custom styling via `CustomBottomNav`

---

## 🎨 UI/UX & Theming

### Theme System
**Two Theme Modes:**
1. **Dark Theme** (default)
2. **Light Theme**

### Color Scheme (Dark Mode Example)
- **Primary**: Rich brand color
- **Surface**: Elevated surfaces (cards, sheets)
- **Background**: Main scaffold background
- **Secondary**: Accent color (#4A7BA7)

### Custom Theme Extension
```dart
class AppThemeExtension extends ThemeExtension {
  // Backgrounds
  Color bgPrimary;
  Color bgSecondary;
  Color surface;
  Color card;
  
  // Text Colors
  Color textPrimary;
  Color textSecondary;
  Color textMuted;
  Color textHint;
  
  // Brand
  Color primary;
  Color accent;
  Color success;
  Color error;
  
  // Spacing
  double spaceXs, spaceSm, spaceMd, spaceLg, spaceXl;
  
  // Text Styles
  TextStyle titleLg, titleMd, bodyLarge, bodyMd;
}
```

### Usage Helper
```dart
extension ThemeX on BuildContext {
  AppThemeExtension get theme => Theme.of(this).extension<AppThemeExtension>()!;
  Color get bg => theme.bgPrimary;
  Color get text => theme.textPrimary;
  // ... more helpers
}
```

### Design Tokens
- **Typography:** Multiple text styles (title, body, caption)
- **Spacing:** Consistent spacing scale (XS, SM, MD, LG, XL)
- **Colors:** Mood-specific colors, semantic colors (success/error/warning)
- **Transitions:** Smooth animations, no janky transitions

---

## 📦 Key Dependencies

### UI & Framework
- `flutter` - Core framework
- `flutter_riverpod` - State management
- `go_router` - Navigation
- `material` - Material Design 3

### Networking & Data
- `dio` - HTTP client
- `eventsource` / `web_socket_channel` - Real-time communication
- `http` - HTTP requests
- `json_annotation` / `json_serializable` - JSON serialization

### Storage
- `flutter_secure_storage` - Secure token storage
- `shared_preferences` - App preferences
- `path_provider` - File system paths

### Audio & Media
- `audioplayers` - Audio playback
- `flutter_sound` - Advanced audio recording
- `record` - Simple audio recording
- `just_audio` - Audio playback (alternative)

### Real-time Communication
- `flutter_webrtc` - WebRTC for voice/video
- `eventsource` - Server-Sent Events

### Authentication
- `google_sign_in` - Google OAuth
- `jwt_decoder` - JWT decoding

### Utilities
- `intl` - Internationalization
- `vibration` - Haptic feedback
- `freezed_annotation` - Code generation
- `fl_chart` - Charts & graphs

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point
│
├── core/                              # Cross-cutting concerns
│   ├── config/
│   │   └── app_config.dart           # API base URL, constants
│   ├── error/
│   │   ├── app_exception.dart        # Base exception class
│   │   ├── network_exception.dart    # Network-specific exceptions
│   │   └── error_mapper.dart         # DioException → AppException
│   ├── network/
│   │   ├── dio_factory.dart          # Dio instance creation
│   │   ├── dio_client.dart           # Dio setup with interceptors
│   │   ├── dio_provider.dart         # Riverpod provider
│   │   └── auth_interceptor.dart     # JWT injection, 401 handling
│   ├── storage/
│   │   ├── token_storage.dart        # Secure token storage
│   │   └── user_scoped_storage.dart  # User-specific data
│   ├── theme/
│   │   ├── app_theme.dart            # Theme definitions (dark/light)
│   │   ├── app_theme_extension.dart  # Custom theme extension
│   │   ├── context_x.dart            # Theme helper extension
│   │   └── theme_controller.dart     # Theme mode notifier
│   └── widgets/
│       ├── shell_screen.dart         # Bottom nav shell
│       └── custom_bottom_nav.dart    # Bottom navigation bar
│
├── data/
│   └── repositories/                  # Data access layer
│       ├── auth_repository.dart
│       ├── mood_repository.dart
│       ├── chat_repository.dart
│       ├── chat_send_repository.dart
│       ├── profile_repository.dart
│       └── voice_repository.dart
│
├── features/                           # Feature modules
│   ├── auth/
│   │   ├── application/
│   │   │   ├── auth_bootstrap.dart
│   │   │   └── auth_repository_provider.dart
│   │   ├── data/
│   │   │   └── auth_models.dart
│   │   └── presentation/
│   │       ├── auth_providers.dart
│   │       ├── auth_state.dart
│   │       ├── auth_controller.dart
│   │       ├── auth_session.dart
│   │       ├── session_invalidator.dart
│   │       ├── token_refresher.dart
│   │       ├── splash_screen.dart
│   │       ├── login_screen.dart
│   │       └── signup_screen.dart
│   │
│   ├── home/
│   │   └── presentation/
│   │       └── home_screen.dart
│   │
│   ├── mood/
│   │   ├── data/
│   │   │   ├── mood_entry.dart
│   │   │   ├── weekly_mood_data.dart
│   │   │   └── mood_entry.dart
│   │   ├── domain/
│   │   │   └── mood_config.dart
│   │   └── presentation/
│   │       ├── mood_controller.dart
│   │       ├── mood_checkin_screen.dart
│   │       ├── mood_history_screen.dart
│   │       ├── mood_insights_screen.dart
│   │       ├── mood_calendar.dart
│   │       ├── mood_note_sheet.dart
│   │       ├── mood_time_utils.dart
│   │       ├── providers/
│   │       │   ├── mood_providers.dart
│   │       │   └── mood_insights_providers.dart
│   │       └── widgets/
│   │           ├── emotional_flow_chart.dart
│   │           ├── emotional_breakdown_section.dart
│   │           └── weekly_trends_section.dart
│   │
│   ├── breath/
│   │   ├── presentation/
│   │   │   ├── breath_controller.dart
│   │   │   ├── breath_providers.dart
│   │   │   ├── breath_screen.dart
│   │   │   └── widgets/
│   │   │       ├── breathing_blob_painter.dart
│   │   │       └── breathing_curve_painter.dart
│   │
│   ├── chat/
│   │   ├── data/
│   │   │   ├── chat_message.dart
│   │   │   ├── chat_thread.dart
│   │   │   ├── full_thread.dart
│   │   │   ├── stream_init_response.dart
│   │   │   ├── chat_feedback.dart
│   │   │   └── chat_stream_service.dart
│   │   └── presentation/
│   │       ├── chat_controller.dart
│   │       ├── chat_providers.dart
│   │       ├── chat_screen.dart
│   │       └── threads_list_screen.dart
│   │
│   ├── voice/
│   │   ├── data/
│   │   │   ├── voice_repository.dart
│   │   │   └── ephemeral_session_api.dart
│   │   ├── domain/
│   │   │   └── voice_session.dart
│   │   ├── presentation/
│   │   │   ├── voice_chat_screen.dart
│   │   │   ├── voice_providers.dart
│   │   │   └── widgets/
│   │   │       └── ParticleBlobPainter.dart
│   │
│   ├── OpenUp/                        # Journaling/Vent feature
│   │   └── presentation/
│   │       ├── vent_screen.dart
│   │       ├── vent_controller.dart
│   │       └── widgets/
│   │           ├── recording_sheet.dart
│   │           ├── recording_waveform.dart
│   │           └── let_go_animation.dart
│   │
│   ├── profile/
│   │   ├── presentation/
│   │   │   ├── profile_controller.dart
│   │   │   └── profile_screen.dart
│   │   └── user_profile.dart
│   │
│   └── settings/
│       ├── data/
│       │   └── app_feedback.dart
│       ├── presentation/
│       │   ├── settings_screen.dart
│       │   ├── feedback_screen.dart
│       │   ├── feedback_form_controller.dart
│       │   ├── feedback_form_state.dart
│       │   └── widgets/
│       │       └── feedback_form_widgets.dart
│       └── settings_controller.dart
│
├── router/
│   └── app_router.dart                # Route definitions
│
└── test/
    └── widget_test.dart
```

---

## 🔄 Data Flow Examples

### Mood Check-in Flow
```
User Opens Home Screen
    ↓
ProfileProvider & MoodControllerProvider load
    ↓
Display Current Mood Card + Affirmation
    ↓
User taps "Update Mood"
    ↓
Navigate to MoodCheckinScreen
    ↓
User selects mood + writes note
    ↓
MoodController.saveMood() called
    ↓
MoodRepository.saveMood() → POST /mood
    ↓
Local cache updated
    ↓
UI updates, navigate back
```

### Chat Message Flow
```
User Opens ChatScreen(threadId)
    ↓
ChatController.loadThread() fetches messages
    ↓
User types message and sends
    ↓
ChatSendRepository.startStream() → POST /chat/:threadId/stream-init
    ↓
Returns StreamInitResponse with streamToken
    ↓
ChatStreamService opens SSE connection
    ↓
Receive streaming response chunks
    ↓
ChatController appends messages to list
    ↓
UI updates in real-time via watch()
```

### Authentication Flow
```
App Launches
    ↓
AuthBootstrap.tryRestoreSession() checks for refresh token
    ↓
  If valid:
    POST /auth/refresh → get new access token
    ↓
    Store tokens → AuthStatus = authenticated
  
  If no token or invalid:
    AuthStatus = unauthenticated
    ↓
    Redirect to /login
```

---

## ✅ Testing & Quality

### Currently
- Widget test template exists
- Error handling with custom exceptions
- Proper logging setup ready

### Recommended
- Unit tests for repositories
- Widget tests for screens
- Integration tests for authentication flow
- Error scenario testing

---

## 🚀 Build & Deployment

### Platforms Supported
- ✅ Android
- ✅ iOS
- ✅ Web (configured)
- ✅ macOS
- ✅ Windows
- ✅ Linux

### Configuration Files
- `android/app/build.gradle.kts` - Android build config
- `android/app/google-services.json` - Firebase config
- `ios/Podfile` - iOS dependencies
- `pubspec.yaml` - Dart/Flutter dependencies

### Environment
- Flutter SDK: ^3.10.1
- Dart SDK: Latest compatible

---

## 🔮 Future Enhancements (Roadmap)

Based on architecture readiness:

1. **Voice Transcription** - Convert voice entries to text
2. **Mood Predictions** - ML-based mood forecasting
3. **Meditation Guidance** - Guided meditations beyond breathing
4. **Social Features** - Share mood insights (privacy-aware)
5. **Therapist Integration** - Connect with mental health professionals
6. **Notifications** - Smart reminders for check-ins
7. **Offline Mode** - Full offline support with sync
8. **Wearable Integration** - Heart rate, sleep data

---

## 📝 Key Implementation Notes

### Best Practices Observed
1. ✅ Error mapping at network boundary
2. ✅ Secure token storage
3. ✅ User-scoped data isolation
4. ✅ Centralized theme management
5. ✅ Dependency injection via Riverpod
6. ✅ Repository pattern for data access
7. ✅ Async state handling with AsyncNotifier
8. ✅ Deep linking support with GoRouter

### Critical Paths
1. **Authentication** - All features depend on this
2. **Networking** - DioClient is central hub
3. **Token Refresh** - Prevents mid-operation auth failures
4. **Error Handling** - Maps all DioExceptions properly
5. **Local Storage** - Ensures offline UX

---

## 🎯 Quick Reference: Common Tasks

### Adding a New Feature
1. Create feature folder: `features/[feature]/`
2. Create sub-folders: `data/`, `domain/`, `presentation/`
3. Add models in `data/`
4. Create Repository in `data/repositories/`
5. Create Controller (Notifier) in `presentation/`
6. Create Provider in `presentation/[feature]_providers.dart`
7. Build UI in `presentation/[feature]_screen.dart`
8. Add routes in `router/app_router.dart`

### Adding an API Endpoint
1. Add endpoint to DioFactory or existing Repository
2. Create request/response models
3. Handle errors with ErrorMapper
4. Add provider if needed
5. Update Controller to use new endpoint

### Theme Customization
1. Edit `AppThemeExtension.dark()` or `.light()`
2. Update `app_theme_extension.dart`
3. Use `context.theme` helper in widgets
4. No hardcoded colors (use theme)

---

**Document Generated:** February 8, 2026  
**App Version:** 1.0.0  
**Status:** Active Development  
