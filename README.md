# HomeEase - E-Commerce & Inventory Management System

HomeEase is a modern, full-featured cross-platform application built with Flutter. It provides a robust and seamless experience for both **Customers** (for browsing, shopping, and tracking orders) and **Admins** (for tracking inventory, managing suppliers, processing orders, and viewing business reports).

---

## 🚀 Key Features

### 👤 Customer App
*   **Authentication & Security:** Email/Password authentication & Google Sign-In via Firebase Auth.
*   **Product Exploration:** Browse products by categories, search, view details, and write reviews.
*   **Wishlist & Cart:** Save items to a wishlist and manage products in the shopping cart.
*   **Checkout & Addresses:** Manage multiple delivery addresses and complete checkout.
*   **Order Tracking:** View order status history and track shipments.
*   **Real-time Notifications:** Receive updates on order status and promotions.

### 💼 Admin Panel / Dashboard
*   **Management Dashboards:** Overview of sales, recent activity, and business analytics.
*   **Inventory Control:** Track stock levels, log stock-in/stock-out events, and manage inventory.
*   **Purchase Orders & Suppliers:** Issue purchase orders and manage supplier contact details.
*   **Category & Brand Management:** Create and organize categories and brands.
*   **Order Processing:** Review, approve, ship, and update order statuses.
*   **Warranty System:** Create and associate warranties with products.

---

## 🛠️ Tech Stack & Dependencies

*   **Frontend Framework:** [Flutter SDK](https://flutter.dev) (Dart)
*   **Database:** [Cloud Firestore](https://firebase.google.com/docs/firestore) (NoSQL database for real-time data sync)
*   **Authentication:** [Firebase Authentication](https://firebase.google.com/docs/auth)
*   **Media & Image Hosting:** [Cloudinary Public API](https://cloudinary.com)
*   **State Management & Services:** Clean, modular service-oriented architecture (Auth, Cart, Category, Inventory, Order, Product, Supplier, etc.)

---

## 📁 Project Directory Structure

```text
lib/
├── app/               # App configuration and routing
├── core/              # Shared constants, themes, and utility functions
├── features/          # Feature-based module separation
│   ├── admin/         # Admin features (Dashboard, Inventory, Suppliers, Orders, Reports)
│   ├── auth/          # Authentication screens (Login, Signup, Forgot Password)
│   ├── customer/      # Customer-facing shopping flow features
│   └── splash/        # Initial launching splash screen
├── models/            # Data models (Product, Order, User, Supplier, etc.)
├── services/          # Services for Firestore APIs, Storage, and Auth logic
└── main.dart          # App entry point
```

---

## ⚙️ Setting Up Locally

### Prerequisites
1.  Install the **[Flutter SDK](https://docs.flutter.dev/get-started/install)** (stable version matches `pubspec.yaml` environment).
2.  Install **Java Development Kit (JDK)** & **Android Studio** (for Android build) / **Xcode** (for iOS build).
3.  Set up a Firebase Project on the **[Firebase Console](https://console.firebase.google.com/)**.

### Step-by-Step Installation
1.  **Clone the repository:**
    ```bash
    git clone https://github.com/laaaiiin9/flutter_dtc_ecommerce.git
    cd app
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Firebase Setup:**
    *   Download your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) from the Firebase Console and place them in their respective platform directories.
    *   Alternatively, configure with FlutterFire CLI:
        ```bash
        flutterfire configure
        ```
    *   Ensure the generated [firebase_options.dart](file:///c:/Users/allai/.flutter-workspace/HomeEase/app/lib/firebase_options.dart) is correct.

4.  **Run the application:**
    ```bash
    flutter run
    ```

---

## 🧪 Testing

Run standard Flutter unit and widget tests:
```bash
flutter test
```
