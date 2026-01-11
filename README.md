# dailynews
A Flutter application that demonstrates Firebase authentication, News API integration, state management, 
pagination, and responsive UI. Users can login, create an account, view news articles, 
see details, and manage their account.

# Features

- 🌍 Country-wise news selection (USA, UK, Canada, Australia)
- 📰 Latest top headlines
- 🔄 Infinite scrolling (pagination)
- 🔁 Pull-to-refresh
- 🔐 Firebase Authentication (Login / Signup)
- 📱 Responsive UI
- 🚀 Release APK build supported

# Tech Stack

- **Flutter (Dart)**
- **Provider** (State Management)
- **REST API (NewsAPI.org)**
- **Firebase Authentication**
- **HTTP Package**
🚀 Setup Instructions

Clone the repository

git clone <your-repo-url>
cd dailynews


# Install dependencies

flutter pub get


# Configure Firebase

Go to Firebase Console
and create a project.

# Add Android apps.

# Download google-services.json for Android and GoogleService-Info.plist for iOS.

# Place them in the respective platform folders:

android/app/google-services.json

# Add News API Key

Sign up at NewsAPI
and get your API key.

Open lib/core/services/news_service.dart and replace _apiKey with your key:

static const String _apiKey = 'YOUR_API_KEY';
# Run the app

flutter run

Make sure your emulator/device has internet access.

# Notes

Country Selector: A dropdown was added in the AppBar to choose different countries. 
Due to News API restrictions on free accounts, sometimes only US news is returned. 
Other countries may not show articles consistently.

Pagination: Works on scrolling down; automatically loads more articles.

Error Handling:error messages for authentication and API errors.

📂 Folder Structure
lib/
├─ core/
│   ├─ providers/     # State management (AuthProvider, NewsProvider)
│   └─ services/      # API and Firebase service classes
├─ models/            # Data models (NewsModel)
├─ ui/
│   ├─ auth/          # Login and Signup screens
│   └─ news/          # NewsListScreen, NewsDetailScreen
└─ main.dart          # App entry point
