# Royal Group App - Flutter Implementation

This project is a Flutter implementation of the Royal Group Employee Self Service application.
It follows the MVVM architecture and includes authentication, dashboard, leave management, and finance approval workflows.

## Prerequisites
- Flutter SDK (Latest Stable)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

## Setup

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Run the Application**
   ```bash
   flutter run
   ```

## Features Implemented
- **MVVM Architecture**: Clean separation of Logic (ViewModel), Data (Model), and UI (View).
- **Authentication**: Login screen with mock MFA (OTP: `1234`).
- **Dashboard**: Dynamic grid menu with navigation.
- **Leave Management**: View leave history and submit new requests.
- **Finance**: Approval inbox with tabs for Finance, Procurement, and HR.
- **Theming**: "Royal Group" Blue theme (extensible for "Sea Palace").

## Directory Structure
- `lib/core`: Reusable widgets, theme, constants.
- `lib/features`: Feature modules (Auth, Dashboard, HR, Finance).
  - `model`: Data classes.
  - `view`: UI Widgets.
  - `viewmodel`: Business Logic & State.
- `lib/main.dart`: Application entry point and Routing.
