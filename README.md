# Swift Ride Tracker 🚗💨

A premium, highly-modular Flutter mini-project demonstrating a modern Ride-Hailing and Delivery booking platform. Built with **Riverpod**, **GoRouter**, and a **Minimalist Monochrome** design system, this app features a complete end-to-end booking lifecycle, role-based navigation, and interactive maps.

Currently running in **100% Offline Mock Mode** for instant, zero-cost testing and development without requiring backend configuration.

---

## ✨ Key Features

### 🔐 Role-Based Architecture
- **Dual Dashboards**: Completely separate UI and navigation flows for Customers and Service Providers.
- **Secure Routing**: Powered by `go_router`, enforcing strict redirection based on authentication state and onboarding completion.

### 🗺️ Interactive Maps & Location
- **OpenStreetMap Integration**: 100% free map tiles rendered seamlessly using `flutter_map` and `latlong2`.
- **Live Tracking Simulation**: Providers broadcast their mock location, which is reactively displayed on the customer's map via Riverpod streams.

### 🔄 Complete Booking Lifecycle
- **State Machine**: Strict progression of booking states (`Requested` → `Accepted` → `En Route` → `Arrived` → `In Progress` → `Payment Pending` → `Completed`).
- **Reactive UI**: The `ActiveBookingCard` updates instantly across both customer and provider dashboards as the state progresses.
- **Checkout Flow**: Simulated payment gateway (Digital & Cash options) with dynamic fare and service fee calculations.
- **History**: Real-time filtering of "Active" and "Past" bookings.

### 🎨 Premium UI/UX
- **Minimalist Monochrome**: A sleek, high-contrast black-and-white theme inspired by top-tier mobility apps (e.g., Uber, Lyft).
- **Glassmorphism**: Subtle frosted-glass widgets leveraging `BackdropFilter`.
- **60FPS Animations**: Powered by `flutter_animate`, featuring buttery smooth staggered fade-ins, sliding text, and Hero transitions.

---

## 🛠️ Technology Stack

* **Framework**: [Flutter](https://flutter.dev/)
* **Language**: Dart
* **State Management**: [flutter_riverpod](https://pub.dev/packages/flutter_riverpod)
* **Routing**: [go_router](https://pub.dev/packages/go_router)
* **Maps**: [flutter_map](https://pub.dev/packages/flutter_map) & [latlong2](https://pub.dev/packages/latlong2)
* **Animations**: [flutter_animate](https://pub.dev/packages/flutter_animate)
* **Location**: [geolocator](https://pub.dev/packages/geolocator)

---

## 🏗️ Project Structure

The codebase strictly follows a **Feature-Based Architecture** to ensure separation of concerns and massive scalability.

```text
lib/
├── core/
│   ├── routing/       # go_router configuration & guards
│   ├── theme/         # Monochrome palette & Material 3 ThemeData
│   └── utils/         # Global utilities (e.g., SnackbarUtils)
├── features/
│   ├── auth/          # Login, Register, Role Selection, Repositories
│   ├── bookings/      # Booking Models, Lifecycle Providers, UI Cards
│   ├── checkout/      # Payment Simulation Screens
│   ├── customer/      # Customer Dashboard, History, Profile
│   ├── maps/          # Map rendering, Geolocator wrappers
│   └── provider/      # Driver Dashboard, Earnings, Profile
├── shared/
│   └── widgets/       # Reusable GlassCards, GlassButtons
├── app.dart           # MaterialApp wrapper
└── main.dart          # Application entry point
```

---

## 🚀 Offline Mock Mode

To allow anyone to clone, run, and test this project instantly without needing to configure Firebase, Google Cloud, or credit cards, the app is currently running in an **In-Memory Mock State**.

* **Authentication**: Typing any email/password instantly generates a mock session in RAM.
* **Database**: Firestore has been replaced with static Dart Lists wrapped in `StreamController`s. This perfectly mimics the reactive nature of a real backend.
* **Data Persistence**: *Note that because data is held in RAM, closing the app will reset your bookings and users.*

---

## 💻 Getting Started

### Prerequisites
* Flutter SDK (`>=3.12.2`)
* Android Studio / VS Code with Flutter extensions installed.

### Installation

1. Clone the repository.
   ```bash
   git clone https://github.com/yourusername/swift_ride_tracker.git
   ```
2. Navigate to the directory.
   ```bash
   cd swift_ride_tracker
   ```
3. Fetch dependencies.
   ```bash
   flutter pub get
   ```
4. Run the app.
   ```bash
   flutter run
   ```

*(Note: No API keys or `google-services.json` files are required to run the current master branch!)*

---

## 🔮 Future Enhancements (Production Integration)
To convert this app to a production-ready state, the following mock layers can easily be swapped back to real services:
1. **Firebase Auth**: Replace the `AuthRepository` mock methods with `FirebaseAuth.instance`.
2. **Cloud Firestore**: Replace the `BookingRepository` `StreamControllers` with active Firestore snapshots. Apply the provided `firestore.rules` for security.
3. **FCM Notifications**: Re-enable `FirebaseMessaging` foreground and background handlers.
4. **Stripe/Braintree**: Replace the 2-second `Future.delayed` mock gateway in `CheckoutScreen` with a real payment SDK.

---
*Developed as a comprehensive Flutter blueprint for modern mobility solutions.*
