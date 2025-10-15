# Secure Video Call

This is a secure video call application built with Flutter and WebRTC. It uses Firebase for signaling and authentication.

## Features

- **Google Sign-In:** Users can authenticate using their Google accounts.
- **Secure Video Calls:** Video calls are secured using WebRTC's end-to-end encryption.
- **User Queue:** A queueing system matches users for video calls.

## Getting Started

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/your-username/secure_video_call.git
    ```
2.  **Set up Firebase:**
    - Create a new Firebase project at [https://console.firebase.google.com/](https://console.firebase.google.com/).
    - Add an Android and/or iOS app to your Firebase project.
    - Download the `google-services.json` file for Android and the `GoogleService-Info.plist` file for iOS.
    - Place the `google-services.json` file in the `android/app` directory.
    - Place the `GoogleService-Info.plist` file in the `ios/Runner` directory.
    - Enable Google Sign-In in the Firebase console.
    - Set up Firestore and enable the required security rules.
3.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
4.  **Run the application:**
    ```bash
    flutter run
    ```

## Project Structure

```
lib/
├── main.dart
├── models/
│   └── user.dart
├── providers/
│   ├── auth_provider.dart
│   ├── call_provider.dart
│   └── queue_provider.dart
├── services/
│   └── auth_service.dart
└── ui/
    └── screens/
        ├── call_screen.dart
        ├── home_screen.dart
        ├── login_screen.dart
        └── splash_screen.dart
```

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
