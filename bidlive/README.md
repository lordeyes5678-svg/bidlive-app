# BidLive — Real-Time Auction App

A Flutter + Firebase real-time live auction platform.

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.0+
- Firebase CLI: `npm install -g firebase-tools`
- Node.js 18+

---

## 1. Firebase Setup

```bash
# Login to Firebase
firebase login

# Create a project at https://console.firebase.google.com
# Then link it
firebase use --add
```

Enable these in Firebase Console:
- **Authentication**: Email/Password + Google Sign-In
- **Firestore Database**: Start in production mode
- **Storage**: Default bucket
- **Cloud Functions**: Upgrade to Blaze plan (required for scheduled functions)

---

## 2. Flutter Setup

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for Flutter
flutterfire configure

# Install dependencies
flutter pub get
```

---

## 3. Environment Variables

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Edit `.env`:
```
STRIPE_PUBLISHABLE_KEY=pk_test_your_key_here
```

---

## 4. Cloud Functions Setup

```bash
cd functions

# Install dependencies
npm install

# Set Firebase Functions config
firebase functions:config:set stripe.secret_key="sk_test_your_key_here"
firebase functions:config:set stripe.webhook_secret="whsec_your_secret_here"

# Build and deploy
npm run build
firebase deploy --only functions
```

---

## 5. Deploy Firestore Rules & Indexes

```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only storage
```

---

## 6. Run the App

```bash
flutter run
```

---

## 📁 Project Structure

```
bidlive/
├── lib/
│   ├── app/                  # Router
│   ├── core/
│   │   ├── constants/        # App constants, categories
│   │   ├── errors/           # Failures & exceptions
│   │   └── theme/            # Light & dark themes
│   ├── data/
│   │   ├── models/           # Firestore models (UserModel, AuctionModel, BidModel)
│   │   └── repositories/     # Repository implementations
│   ├── domain/
│   │   ├── entities/         # Pure Dart entities
│   │   ├── repositories/     # Abstract repository interfaces
│   │   └── usecases/         # Business logic use cases
│   └── presentation/
│       ├── providers/        # Riverpod providers
│       ├── screens/          # All screens
│       └── widgets/          # Reusable widgets
├── functions/
│   └── src/index.ts          # All 8 Cloud Functions
├── firestore.rules            # Security rules
├── firestore.indexes.json     # Composite indexes
├── storage.rules              # Storage security rules
└── firebase.json              # Firebase config
```

---

## 🔧 Key Features

| Feature | Implementation |
|---|---|
| Real-time bids | Firestore streams |
| Bid validation | Cloud Function transaction |
| Wallet hold/release | Firestore transaction |
| Auto-bid | Cloud Function trigger |
| Auction start/end | Scheduled Cloud Functions (every 1 min) |
| Push notifications | Firebase Cloud Messaging (FCM) |
| Payments | Stripe PaymentIntent |
| Image upload | Firebase Storage |
| Auth | Firebase Auth + Google Sign-In |
| State management | Riverpod |
| Navigation | GoRouter with deep linking |
| Theme | Dark/Light with toggle |

---

## 🧪 Running Tests

```bash
flutter test
```

---

## 📦 Local Emulator (Development)

```bash
firebase emulators:start
```

Then in `main.dart`, connect to emulators:

```dart
// Add before Firebase.initializeApp()
FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
```

---

## 🔑 Stripe Test Cards

| Card | Number |
|---|---|
| Success | 4242 4242 4242 4242 |
| Decline | 4000 0000 0000 0002 |
| 3D Secure | 4000 0025 0000 3155 |

Use any future expiry, any CVC, any ZIP.

---

## 📄 License

MIT
