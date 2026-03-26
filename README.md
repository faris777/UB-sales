# 🥤 United Beverage — Sales Registration App

A Flutter mobile application for field sales representatives to register daily sales, track outlet visits, capture GPS locations, and calculate incentives in real time. Built on Firebase with live Firestore data.

---

## ✨ Features

- 🔐 **Salesman Authentication** — Login with User ID and password stored in Firestore
- 🏪 **Outlet Selection** — Cascading dropdowns: Area → Distributor → Outlet
- 📡 **Auto Channel Detection** — Channel type (Stockist / Kebele) auto-fills from outlet data
- 💰 **Incentive Calculator** — Automatically calculates incentive based on channel type and drop size
- 📍 **GPS Location Capture** — Records salesman's exact coordinates at time of sale
- 📋 **Daily Sales History** — Each salesman can view their own registered sales
- 🛠️ **Admin Panel** — View all sales across all salesmen
- 📊 **Excel Seed Data** — Outlets and salesmen managed via `firebase_seed_data.xlsx`

---

## 🗂️ Project Structure

```
lib/
├── main.dart
├── models/
│   ├── outlet.dart              # Outlet data model (maps Firestore fields)
│   ├── daily_sale.dart          # Sale transaction model
│   └── salesman.dart            # Salesman account model
├── screens/
│   ├── login/
│   │   └── login_screen.dart
│   ├── sales/
│   │   └── sales_registration_screen.dart
│   └── admin/
│       └── admin_screen.dart
├── services/
│   ├── auth_service.dart        # Login / session management
│   └── firestore_service.dart   # All Firestore reads and writes
└── utils/
    └── incentive_calculator.dart  # Incentive calculation logic

seed/
├── feed_firestore.js            # Node.js Firestore seeding script
└── firebase_seed_data.xlsx      # Master data: salesmen + outlets
```

---

## 🔥 Firebase Collections

### `salesman`
| Field | Type | Description |
|-------|------|-------------|
| `name` | String | Full name |
| `userId` | Number | Login ID (e.g. 101000) |
| `password` | Number | Login password |

### `outlet`
| Field | Type | Description |
|-------|------|-------------|
| `area` | String | e.g. `Area 2 / Lafto` |
| `distributor` | String | Distributor name |
| `landmark` | String | Sub-location |
| `nameEn` | String | Outlet name (English) |
| `nameAm` | String | Outlet name (Amharic) |
| `ownerName` | String | Owner's name |
| `ownerPhone` | String | Owner's phone number |
| `channel` | String | `Stockist` or `Kebele` |

### `daily_sales`
| Field | Type | Description |
|-------|------|-------------|
| `salesmanUserId` | Number | Linked salesman |
| `salesmanName` | String | Salesman full name |
| `area` | String | Selected area |
| `distributor` | String | Selected distributor |
| `outletNameEn` | String | Outlet name (English) |
| `outletNameAm` | String | Outlet name (Amharic) |
| `ownerName` | String | Outlet owner |
| `ownerNumber` | String | Owner phone |
| `latitude` | Number | GPS latitude |
| `longitude` | Number | GPS longitude |
| `dropSize` | Number | Crates delivered |
| `channelType` | String | Stockist / Kebele |
| `incentive` | Number | Calculated incentive |
| `registeredAt` | Timestamp | Time of registration |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter](https://flutter.dev/docs/get-started/install) `>=3.10.0`
- [Firebase CLI](https://firebase.google.com/docs/cli)
- A Firebase project with Firestore enabled

### 1. Clone the repo

```bash
git clone https://github.com/your-username/united-beverage.git
cd united-beverage
```

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Connect Firebase

```bash
flutterfire configure
```

This generates `lib/firebase_options.dart` for your project.

### 4. Seed Firestore data

```bash
cd seed
npm install firebase-admin xlsx
node feed_firestore.js
```

> Requires `serviceAccountKey.json` from:
> Firebase Console → Project Settings → Service Accounts → Generate new private key

### 5. Run the app

```bash
flutter run
```

---

## 🌱 Seeding Data

Outlet and salesman data is managed in `firebase_seed_data.xlsx`:

| Sheet | Description |
|-------|-------------|
| `Salesman` | 17 salesmen with User IDs and passwords |
| `Outlet` | 583 outlets across 5 areas |
| `Firebase Seed Instructions` | Step-by-step import guide |

To re-seed after updating the Excel:
```bash
node seed/feed_firestore.js
```

> ⚠️ This appends new documents. Delete the existing `outlet` and `salesman` collections in Firestore Console before re-seeding to avoid duplicates.

---

## 💡 Incentive Calculation

Defined in `lib/utils/incentive_calculator.dart`:

| Channel | Rate |
|---------|------|
| Stockist | 5 birr × drop size (crates) |
| Kebele | 3 birr × drop size (crates) |

Update the rates in `incentive_calculator.dart` to match your business rules.

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Authentication |
| `cloud_firestore` | Database |
| `geolocator` | GPS location |
| `geocoding` | Reverse geocoding |
| `provider` | State management |
| `intl` | Date formatting |
| `excel` | Excel export |
| `permission_handler` | Runtime permissions |

---

## 🗺️ Areas Covered

| Area | Distributor |
|------|-------------|
| Area 1 / Burayu | ABEL BEKELE JOGORA |
| Area 2 / Lafto | GETAHUN GASHE TADESSE |
| Area 3 / Akaki Kality | TIKUR WEHA TRADING ONE MEMBER |
| Area 4 / Yeka/Bole | HBAS TRADING PLC |
| Area 5 / Lideta | ANABONI P.L.C |

---

## 🔒 Security Notes

Never commit sensitive files to the repo. Add these to `.gitignore`:

```gitignore
# Firebase
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
lib/firebase_options.dart
seed/serviceAccountKey.json

# Flutter
.dart_tool/
build/
*.g.dart
```

---

## 🤝 Contributing

1. Fork the repo
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'Add your feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📄 License

This project is proprietary software for United Beverage internal use.

---

> Built with ❤️ using Flutter & Firebase




