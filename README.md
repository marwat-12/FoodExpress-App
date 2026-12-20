<div align="center">

# 🍔 FoodExpress

**A Flutter food delivery app with customer ordering, Firebase backend, and a full admin panel.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Firestore](https://img.shields.io/badge/Cloud_Firestore-FFA000?style=for-the-badge&logo=firebase&logoColor=white)

[![FoodExpress real app screenshots](assets/preview.gif)](assets/preview.mp4)

**[▶ Watch preview video](assets/preview.mp4)**

## 🎬 Watch the App



https://github.com/user-attachments/assets/2a114171-a1c3-4395-884e-3aa13a39c3a1



</div>

---

## 📖 About

FoodExpress is a complete food delivery application built with **Flutter and Dart** for a Mobile Application Development semester project. Customers browse food items by category, search, manage a cart, check out with local payment options, and track their orders. An **admin panel** inside the same app manages products, orders, payments, notifications, support and settings. **Firebase** provides authentication and the cloud database.

> The screenshots in this README are real screens of the app, taken from the project assignment documents.

## ✨ Features

### Customer App
- 🎬 Three-step splash/onboarding flow, then login and sign up
- 🔐 Firebase Authentication, including Google Sign-In and Sign in with Apple packages
- 🏠 Home screen with categories: All, Pizza, Biryani, Burger, Dessert, Drink, Fries
- 🔍 Search food items, with spicy tags, sizes, flavors and delivery time per item
- 🛒 Cart with quantity controls, bill details and delivery fee
- 💳 Checkout with delivery address, delivery type (Express / Contactless), promo code
- 💵 Payment methods: Cash on Delivery, EasyPaisa, JazzCash, Credit/Debit Card
- 📦 My Orders, order success screen and notifications
- ❤️ Favorites, saved addresses, edit profile, help and support

### Admin Panel
- 📊 Admin home dashboard
- 🧾 Manage orders and payments
- 🍕 Manage products (menu items stored in Firestore)
- 🔔 Admin notifications, support requests and settings

## 📱 Screenshots

Real app screens from the project assignment:

| Welcome | Login | Home | Restaurant |
|---|---|---|---|
| ![Welcome](assets/screenshots/01-welcome.png) | ![Login](assets/screenshots/02-login.png) | ![Home](assets/screenshots/03-home.png) | ![Restaurant](assets/screenshots/04-restaurant.png) |

| Cart | Checkout | Order Placed | My Orders |
|---|---|---|---|
| ![Cart](assets/screenshots/05-cart.png) | ![Checkout](assets/screenshots/06-checkout.png) | ![Order placed](assets/screenshots/07-order-placed.png) | ![My orders](assets/screenshots/08-my-orders.png) |

| Onboarding | Location | Create Account | Search |
|---|---|---|---|
| ![Onboarding](assets/screenshots/09-onboarding.png) | ![Location](assets/screenshots/10-location.png) | ![Create account](assets/screenshots/11-create-account.png) | ![Search](assets/screenshots/12-search.png) |

| Favorites | Payment Methods | My Addresses | Notifications |
|---|---|---|---|
| ![Favorites](assets/screenshots/13-favorites.png) | ![Payment methods](assets/screenshots/14-payment-methods.png) | ![My addresses](assets/screenshots/15-my-addresses.png) | ![Notifications](assets/screenshots/17-notifications.png) |

### Admin Panel

| Admin Dashboard |
|---|
| ![Admin dashboard](assets/screenshots/16-admin-dashboard.png) |

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart SDK ^3.11) |
| Backend | Firebase Core, Firebase Auth, Cloud Firestore, Firebase Realtime Database |
| Sign-in | Google Sign-In, Sign in with Apple |
| Device | Geolocator and Geocoding for location, Image Picker for photos |
| Platforms | Android, iOS, Web, Windows, macOS, Linux folders included |
| CI | GitHub Actions Dart workflow (`.github/workflows/dart.yml`) |

## 📂 Project Structure

```text
FoodExpress-App/
├── lib/
│   ├── main.dart                  App entry, Firebase init, splash flow
│   ├── splash_screen_one.dart     Onboarding screens (one, two, three)
│   ├── login_screen.dart          Login, sign up, forgot password
│   ├── home_screen.dart           Categories, items, search entry
│   ├── search_screen.dart         Food search
│   ├── cart_screen.dart           Cart and bill details
│   ├── checkout_screen.dart       Address, delivery type, payment
│   ├── payment_methods_screen.dart
│   ├── my_orders_screen.dart      Orders and order success
│   ├── favorites_screen.dart
│   ├── profile_screen.dart        Profile, addresses, edit profile
│   ├── notifications_screen.dart
│   ├── help_support_screen.dart
│   ├── product_model.dart         Product model with sizes and flavors
│   ├── services/                  App service and database manager
│   └── admin/                     Admin home, orders, products,
│                                  payments, notifications, support, settings
├── android/  ios/  web/           Platform projects
├── assets/                        Preview GIF, video and real screenshots
├── firebase.json                  Firebase configuration
└── pubspec.yaml                   Dependencies
```

## 🚀 How to Run

Prerequisites: Flutter SDK, Android Studio or VS Code, and a Firebase project.

```bash
git clone https://github.com/marwat-12/FoodExpress-App.git
cd FoodExpress-App
flutter pub get
flutter run
```

For Chrome: `flutter run -d chrome`. For a web build: `flutter build web`.

> Note: the app initializes Firebase on startup (`lib/firebase_options.dart` and `android/app/google-services.json`). To run it with your own backend, create a Firebase project, enable Authentication and Cloud Firestore, and replace those configuration files with your own.

## 📄 Documents Included

- `README.md` — this document
- `assets/preview.gif` and `assets/preview.mp4` — real screenshot slideshow and video
- `assets/screenshots/` — real app screenshots from the assignment (all customer screens plus the admin dashboard)

## 👨‍💻 Author

**Mudassir Ghazi** — BS Software Engineering student, Islamabad, Pakistan

GitHub: [github.com/marwat-12](https://github.com/marwat-12)

---

⭐ If you find this project useful, consider giving the repository a star!
