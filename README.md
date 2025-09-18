# Blog Mobile App

A Flutter mobile application for the blog platform, built to match the web application functionality.

## Features

- **User Authentication**: Login and registration
- **Post Management**: Create, edit, delete, and view posts
- **AI Integration**: AI-powered content generation using Google Gemini
- **Rich Text Editor**: HTML-based content editor
- **Image Upload**: Featured image support
- **Tag System**: Categorize posts with tags
- **Responsive Design**: Optimized for mobile devices
- **State Management**: Provider pattern for state management
- **Navigation**: GoRouter for navigation

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Backend API running on `https://blogs-backend-ktdg.onrender.com`

### Installation

1. Clone the repository
2. Navigate to the mobile directory
3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Create a `.env` file in the mobile directory with:

   ```
   API_URL=https://blogs-backend-ktdg.onrender.com/api
   GEMINI_API_KEY=your_gemini_api_key_here
   ```

5. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── providers/               # State management
│   ├── auth_provider.dart
│   └── posts_provider.dart
├── screens/                 # UI screens
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── create_post_screen.dart
│   ├── edit_post_screen.dart
│   ├── post_detail_screen.dart
│   ├── profile_screen.dart
│   └── dashboard_screen.dart
├── services/                # API and external services
│   ├── api_service.dart
│   └── gemini_service.dart
└── widgets/                 # Reusable widgets
    ├── loading_widget.dart
    ├── navigation_drawer.dart
    └── post_card.dart
```

## API Integration

The app connects to the backend API for:

- User authentication
- Post CRUD operations
- User management
- Image uploads

## AI Features

- **Title Suggestions**: Generate AI-powered title suggestions based on content
- **Content Generation**: Generate blog post content using AI
- **Content Improvement**: Enhance existing content with AI

## Dependencies

- `provider`: State management
- `go_router`: Navigation
- `http`: API calls
- `shared_preferences`: Local storage
- `html_editor_enhanced`: Rich text editor
- `image_picker`: Image selection
- `google_generative_ai`: AI integration
- `flutter_markdown`: Markdown rendering
- `cached_network_image`: Image caching
- `intl`: Date formatting
- `fluttertoast`: Toast notifications

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.
