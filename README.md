# KuisApp

A Flutter-based learning application with quiz functionality, user authentication, and course management.

## Features

### User Authentication & Profile Management
- **Secure Login/Register**: Firebase Authentication with email/password
- **Profile Management**: Update username, password, and avatar
- **Account Settings**: Secure password updates with bcrypt hashing
- **Avatar Selection**: Choose from predefined avatar options

### Course Management
- **Dynamic Course Display**: Real-time course data from Firestore
- **Chapter Progress Tracking**: Individual chapter completion status
- **Progress Visualization**: Visual progress bars and completion indicators
- **Dynamic Lesson Count**: Actual chapter count displayed on course cards

### Quiz System
- **Module-based Quizzes**: Quizzes specific to each learning module
- **Score Tracking**: Automatic score calculation and storage
- **Certificate Eligibility**: Download certificates only with 75%+ quiz scores
- **Progress-based Access**: Quiz button appears only after 100% chapter completion

### Security Features
- **Password Security**: bcrypt hashing for password storage
- **Firebase Integration**: Secure authentication and data storage
- **Input Validation**: Comprehensive form validation
- **Error Handling**: Graceful error handling and user feedback

### UI/UX Features
- **Modern Design**: Clean, intuitive interface
- **Responsive Layout**: Adapts to different screen sizes
- **Loading States**: Proper loading indicators
- **Error Feedback**: Clear error messages and validation

## Recent Updates

### Certificate Download Requirements
- **Score Threshold**: Certificates can only be downloaded when quiz score ≥ 75%
- **Progress Tracking**: Quiz scores are automatically saved and tracked per module
- **Conditional Display**: Download button only appears when all requirements are met

### Profile Page Simplification
- **Removed Learning History**: Simplified profile page with focus on essential features
- **Streamlined Settings**: Only Account Settings and Logout options available
- **Cleaner Interface**: Reduced complexity for better user experience

### Enhanced Course Management
- **Real-time Username Display**: Username fetched from Firestore via Provider
- **Avatar Integration**: User avatar displayed on home page with profile navigation
- **Dynamic Content**: All course information dynamically loaded from database

## Technical Architecture

### State Management
- **Provider Pattern**: Centralized state management with Provider
- **Reactive Updates**: UI automatically updates when data changes
- **Local Storage**: SharedPreferences for offline data persistence

### Data Flow
- **Firebase Firestore**: Primary data source for courses and user profiles
- **Firebase Auth**: User authentication and session management
- **Local Storage**: Progress tracking and user preferences

### Security Implementation
- **Password Hashing**: bcrypt for secure password storage
- **Input Sanitization**: Comprehensive validation and sanitization
- **Secure Storage**: No plain text passwords stored anywhere

## Getting Started

1. Clone the repository
2. Install dependencies: `flutter pub get`
3. Configure Firebase (add google-services.json)
4. Run the app: `flutter run`

## Dependencies

- Flutter SDK
- Firebase (Auth, Firestore)
- Provider (State Management)
- SharedPreferences (Local Storage)
- bcrypt (Password Hashing)
- http (Network Requests)

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
├── pages/                    # UI screens
├── provider/                 # State management
├── services/                 # Business logic
└── widgets/                  # Reusable components
```
