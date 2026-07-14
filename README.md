# 🚌 Bus Booking App — Flutter Frontend

A premium, cross-platform **Flutter** frontend for the Bus Ticket Booking System. Built for conductors to book passenger seats, view optimal boarding sequences, and track real-time boarding status.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

---

## 📱 Screens

### 🎫 Screen 1 — Book Seats
- Select a travel date using a date picker
- Enter passenger mobile number with validation
- Interactive **2×2 seat layout** (15 rows: A–O, seats 1–4)
- Seat states:
  - 🟢 **Available** — Ready to book
  - 🔵 **Selected** — Chosen by conductor
  - 🔴 **Booked** — Already reserved (disabled)
- Enforces max **6 seats per mobile per day**
- Booking confirmation dialog with Booking ID, date, mobile, and seats

### 🚍 Screen 2 — Boarding Sequence
- Filter by travel date
- Displays bookings in **optimal boarding order** (farthest seat first)
- Live stats: Total / Boarded / Pending counts
- **Mark Boarded** button per passenger (optimistic UI update)
- Disabled after marking — prevents double-boarding

---

## 🛠️ Tech Stack

| Tech | Purpose |
|---|---|
| Flutter 3.x | Cross-platform UI framework |
| Dart 3.x | Programming language |
| `http` | REST API calls to Spring Boot backend |
| `provider` | State management |
| `intl` | Date formatting |
| `google_fonts` | Poppins font for premium typography |

---

## 📁 Project Structure

```
bus_booking_ui/
├── lib/
│   ├── main.dart                  # App entry point + dark theme + navigation
│   ├── screens/
│   │   ├── booking_screen.dart    # Seat booking UI
│   │   └── boarding_screen.dart   # Boarding sequence UI
│   └── services/
│       └── api_service.dart       # All API calls to Spring Boot backend
├── test/
│   └── widget_test.dart
└── pubspec.yaml
```

---

## 🔌 Backend API Integration

This app connects to the **Spring Boot Bus Booking backend** running at `http://localhost:8080`.

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/bookings` | Create a new booking |
| `GET` | `/api/bookings?date=YYYY-MM-DD` | Get all bookings by date |
| `GET` | `/api/bookings/boarding?date=YYYY-MM-DD` | Get optimal boarding sequence |
| `PUT` | `/api/bookings/{bookingId}/board` | Mark a passenger as boarded |

> ⚙️ To change the backend URL, update `_baseUrl` in [`lib/services/api_service.dart`](lib/services/api_service.dart).

---

## ⚙️ Setup & Run

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x stable)
- [Spring Boot Backend](https://github.com/vantakujagadeesh/bus-booking-backend-main) running on `localhost:8080`
- Chrome browser (for web mode)

### 1. Clone the Repository

```bash
git clone https://github.com/vantakujagadeesh/flutter-bus-booking-app.git
cd flutter-bus-booking-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the App

**Web (Chrome):**
```bash
flutter run -d chrome
```

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

**macOS Desktop:**
```bash
flutter run -d macos
```

---

## 🧠 Boarding Optimization Algorithm

Passengers are sorted by their **farthest seat number (descending)** before boarding.

**Why it works:**
- Passengers in the back board first
- No one blocks people behind them
- Minimizes total boarding time to ~60 seconds vs. worst-case 180 seconds

**Example:**
```
Booking B3 → Seats: O1, O2  → boards 1st
Booking B2 → Seats: G3       → boards 2nd
Booking B1 → Seats: A1       → boards last
```

---

## 🎨 Design System

| Element | Value |
|---|---|
| Primary Color | `#6C63FF` (Purple) |
| Accent Color | `#00D8A8` (Teal) |
| Background | `#0F0F1A` (Deep Dark) |
| Surface | `#1A1A2E` |
| Card | `#16213E` |
| Font | Poppins (Google Fonts) |
| Theme | Dark Mode |

---

## 🔒 Validations

- Mobile number must be at least 10 digits
- At least 1 seat must be selected
- Maximum 6 seats per mobile number per day (enforced by backend)
- Cannot select already-booked seats
- Date picker restricts past dates for new bookings

---

## 🚀 Future Improvements

- [ ] JWT Authentication for conductor login
- [ ] Real-time seat locking via WebSocket
- [ ] Push notifications for boarding alerts
- [ ] Offline support with local caching
- [ ] Print boarding pass as PDF

---

## 👨‍💻 Author

**Vantaku Jagadeesh**  
Flutter Frontend for the Bus Booking Conductor System.

Backend repository: [bus-booking-backend-main](https://github.com/vantakujagadeesh/bus-booking-backend-main)
