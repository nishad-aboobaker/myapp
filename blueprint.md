# Project Blueprint

## Overview

This document outlines the architecture and implementation of the Secure Video Call application.

## Features

- **Google Sign-In:** Users can authenticate using their Google accounts.
- **Secure Video Calls:** Video calls are secured using WebRTC's end-to-end encryption.
- **User Queue:** A queueing system matches users for video calls.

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

## Providers

- **AuthProvider:** Manages user authentication state.
- **CallProvider:** Handles the WebRTC signaling and call logic.
- **QueueProvider:** Manages the user queue for call matching.

## UI

- **SplashScreen:** The initial screen that checks the user's authentication state.
- **LoginScreen:** Allows users to sign in with Google.
- **HomeScreen:** The main screen where users can join the call queue.
- **CallScreen:** The screen for the video call itself.
