# 💳 Velocizzatore Payments

Velocizzatore Payments is a **Flutter-based POS-style application** designed to handle fast payments, fiscal cart management, and transaction submission to a remote backend.  
It is optimized for cashier and retail environments where **speed, clarity, and reliability** are essential.

---

## 📱 Overview

The application allows the operator to:

- Quickly enter amounts using a numeric keypad
- Build a fiscal cart with VAT handling
- Select a payment method
- Send transactions to a backend service
- View and manage transaction history
- Configure business and payment settings

Receipt printing support is present in the codebase but currently disabled.

---

## ✨ Features

- 🔢 Fast numeric keypad input
- 🛒 Fiscal cart management with VAT
- 💰 Multiple payment methods
- 📡 REST backend integration
- 📜 Transaction history and cancellation
- ⚙️ Configuration and settings screen
- 🖨️ POS printer support (disabled)

---

## 🧰 Tech Stack

- **Flutter**
- **Dart**
- **Material Design**
- **REST APIs**
- **Shared Preferences**
- **UUID**

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK **≥ 3.0**
- Android Studio or VS Code
- Android Emulator or physical Android device

Verify Flutter installation:

```bash
flutter doctor




Installation

Clone the repository:
git clone git@github.com:fradom22/Velocizzatore-Pagamenti.git
cd Velocizzatore-Pagamenti

Install dependencies:
flutter pub get

Run the Application
flutter run


📂 Project Structure
lib/
 ├── main.dart
 ├── screens/
 │   ├── home_screen.dart
 │   ├── configurazione_screen.dart
 │   └── transazioni_screen.dart
 ├── services/
 ├── models/
 └── utils/
