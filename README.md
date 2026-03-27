# TITA App

A Flutter application for Timetable & Device Management, designed for ESP32/ESP8266 IoT deployments.

---

## 📱 Features

- **Splash Screen** with animated logo
- **Authentication**: Register with role selection, Login with auto role-based routing
- **Admin Dashboard**:
  - Manage Devices (add, view, assign users)
  - Manage Users (view, remove)
  - Manage Timetable (CRUD per device per day)
  - Send TTS (single or broadcast to multiple devices)
  - Chat (group per device)
- **User Dashboard**:
  - View assigned devices
  - View timetable (with live "NOW" indicator)
  - Chat within device groups

---

## 🗂️ Folder Structure

```
lib/
├── main.dart
├── constants/
│   ├── app_constants.dart       # API endpoints, storage keys
│   └── app_theme.dart           # Colors, typography, widget themes
├── models/
│   ├── user_model.dart
│   ├── device_model.dart
│   ├── timetable_model.dart
│   └── chat_message_model.dart
├── services/
│   ├── api_service.dart         # Base HTTP client
│   ├── auth_service.dart
│   ├── device_service.dart
│   ├── timetable_service.dart
│   ├── tts_service.dart
│   ├── chat_service.dart
│   └── user_service.dart
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── chat_screen.dart         # Shared between admin & user
│   ├── admin/
│   │   ├── admin_dashboard.dart
│   │   ├── admin_devices_screen.dart
│   │   ├── admin_users_screen.dart
│   │   ├── admin_timetable_screen.dart
│   │   ├── admin_tts_screen.dart
│   │   └── admin_chats_screen.dart
│   └── user/
│       ├── user_dashboard.dart
│       ├── user_devices_screen.dart
│       └── user_timetable_screen.dart
└── widgets/
    └── app_widgets.dart         # All reusable UI components
```

---

## 🚀 Getting Started

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Configure backend URL

Edit `lib/constants/app_constants.dart`:

```dart
static const String baseUrl = 'https://your-backend.com/api';
```

### 3. Run

```bash
flutter run
```

---

## 🔌 Backend Integration

The app expects the following REST endpoints:

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/register` | Register user |
| POST | `/auth/login` | Login, returns `{ token, role, user_id, email }` |
| GET | `/devices` | List devices |
| POST | `/devices` | Create device |
| DELETE | `/devices/:id` | Delete device |
| POST | `/devices/:id/users` | Assign user to device |
| GET | `/timetable?device_id=` | Get timetable entries |
| POST | `/timetable` | Create entry |
| PUT | `/timetable/:id` | Update entry |
| DELETE | `/timetable/:id` | Delete entry |
| POST | `/tts` | Send TTS to device |
| POST | `/tts/broadcast` | Send TTS to multiple devices |
| GET | `/chat?device_id=` | Get messages |
| POST | `/chat` | Send message |
| GET | `/users` | List all users (admin) |
| DELETE | `/users/:id` | Delete user (admin) |

### Auth Token

Login response should include:
```json
{
  "token": "jwt-token-here",
  "role": "admin",
  "user_id": "123",
  "email": "user@example.com"
}
```

All authenticated requests include: `Authorization: Bearer <token>`

---

## 🎨 Design System

- **Background**: White (#FFFFFF)
- **Primary**: Black (#0A0A0A)
- **Accent**: Light gray (#F0F0F0)
- **Typography**: Inter (via Google Fonts)
- **Border radius**: 12–16px
- **Animations**: flutter_animate (fade, slide, scale)

---

## 📦 Dependencies

```yaml
http: ^1.2.0              # API requests
shared_preferences: ^2.2.2 # Session storage
provider: ^6.1.1           # State management
google_fonts: ^6.1.0       # Inter font
flutter_animate: ^4.5.0    # Animations
intl: ^0.19.0              # Date formatting
timeago: ^3.6.0            # Relative time
```

---

## 🔧 Placeholder Data

All screens include placeholder data so the UI is fully functional for demo without a backend. The services return sample data when the backend is unavailable or returns an error.
