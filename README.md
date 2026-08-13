# ConnectAI – Real-Time Communication & AI Assistant

ConnectAI is a modern Flutter-based communication application designed for real-time messaging and connected conversations. The application provides essential communication features such as authentication, user profiles, one-to-one messaging, group conversations, media and file sharing, notifications, search, and an AI-powered assistant.

The project was developed as a complete communication application based on the final project idea **“Communication”**, with an additional AI Assistant feature to provide a unique experience.

## Features

### Authentication

* User registration and login
* Supabase authentication
* Forgot password functionality
* Secure user session handling

### User Profiles

* User profile information
* Profile image upload and display
* Edit profile functionality
* Profile settings

### Real-Time Messaging

* One-to-one conversations
* Real-time message updates
* Message timestamps
* Latest message display
* Message deletion
* Online communication interface

### Media & File Sharing

* Select and send images from gallery
* Send documents/files
* Supabase Storage integration
* Open shared files from chat
* Image preview inside conversations

### Groups

* Group conversation support
* Create group functionality
* Group management interface

### Notifications

* New message notifications
* Notification screen
* Notification controls

### Search

* Search functionality from the home screen
* Quick access to conversations and users

### AI Assistant

* AI-powered communication assistant
* Provides AI-generated responses and assistance
* Implemented using the Gemini API
* Tested successfully during development

> **Note:** The AI Assistant requires a valid Gemini API configuration. The API key is not included in the public source code for security reasons.

## Technology Stack

* **Flutter**
* **Dart**
* **Supabase**
* **Supabase Authentication**
* **Supabase PostgreSQL Database**
* **Supabase Storage**
* **Supabase Realtime**
* **Gemini API**
* **GetX**
* **BLoC / flutter_bloc**
* **Equatable**
* **Flutter Dotenv**
* **Google Fonts**
* **Flutter ScreenUtil**
* **Image Picker**
* **File Picker**
* **URL Launcher**
* **Intl**

## Project Architecture

The project follows a structured, feature-oriented architecture to keep the application organized and maintainable.

```text
lib/
├── blocs/
├── models/
├── repositories/
├── screens/
├── services/
├── widgets/
└── main.dart
```

The application separates UI, business logic, repositories, services, and reusable widgets to support scalable development.

## Backend

ConnectAI uses **Supabase** as its backend.

The backend is responsible for:

* User authentication
* User profiles
* Conversations
* Conversation members
* Messages
* Notifications
* Media and file storage
* Real-time message synchronization

Sensitive credentials such as API keys are intentionally excluded from the repository.

## Environment Configuration

Create a `.env` file in the project root and add the required API credentials.

Example:

```env
GEMINI_API_KEY=YOUR_GEMINI_API_KEY
```

Do **not** commit the actual `.env` file or real API keys to GitHub.

An `.env.example` file is provided as a template.

## Packages Used

Main packages used in the project include:

* `supabase_flutter`
* `flutter_bloc`
* `equatable`
* `get`
* `flutter_dotenv`
* `google_fonts`
* `flutter_screenutil`
* `image_picker`
* `file_picker`
* `url_launcher`
* `intl`

## Getting Started

### 1. Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

### 2. Open the project

```bash
cd connect_ai
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure environment variables

Create a `.env` file in the project root and add the required credentials.

```env
GEMINI_API_KEY=YOUR_GEMINI_API_KEY
```

### 5. Run the application

```bash
flutter run
```

## Building the APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Security

Sensitive credentials are not included in the public repository.

The following files should not be committed:

```text
.env
.env.*
```

Only the example configuration should be shared:

```text
.env.example
```

## Final Project Requirements

ConnectAI was developed to fulfill the requirements of the **Communication** final project challenge.

The application includes:

* Real-time communication
* Authentication
* User profiles
* Media/file sharing
* Notifications
* Group communication
* Search
* AI-powered unique functionality

## Screenshots

Screenshots of the application will be added here to showcase the main screens and functionality.

Recommended screenshots:

1. Login / Authentication
2. Home / Conversations
3. Chat Screen
4. Profile / Settings
5. AI Assistant

## Project Status

**Status: Completed and prepared for final submission.**

The major application features have been implemented and tested. The project is prepared for release APK generation, source-code submission, GitHub submission, screenshots, and final evaluation.

## Author

**ConnectAI – Flutter Communication Application**

Developed as a final Flutter project demonstrating mobile application development, backend integration, real-time communication, and AI integration.
