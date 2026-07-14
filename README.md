# Bus Ticket Booking System (Conductor App) - Flutter Frontend

A modern, cross-platform (Web/Mobile/Desktop) frontend application for the Bus Ticket Booking System, built using Flutter. This app allows a bus conductor to book seats, enforce booking constraints, view optimal boarding sequences, and track boarding status in real-time.

## 🧭 Overview

This application serves as the user interface for the conductor to interact with the backend API. It features a dark, premium aesthetic using the Google Poppins font and provides an interactive 2x2 seat map.

## ✨ Features

### Screen 1: Book / Update Booking
*   **Travel date selection** via a date picker.
*   **Mobile number input** with validation (minimum 10 digits).
*   **Interactive 2×2 seat layout (15 rows: A–O)**.
*   **Seat states:**
    *   Available (Green)
    *   Selected (Blue)
    *   Booked (Red/Disabled)
*   **Constraints:**
    *   Maximum **6 seats per mobile per day**.
    *   Prevents booking already reserved seats.
*   **On success:**
    *   Shows a confirmation dialog with **Booking ID, date, mobile, and selected seats**.

### Screen 2: Booking List & Boarding Tracking
*   **Filter by travel date**.
*   **Displays:**
    *   Sequence Number (optimal order calculated by the backend).
    *   Booking ID.
    *   Seats.
    *   Mobile number.
    *   Boarding status.
*   **"Mark Boarded" button** to update passenger status in real-time.

## 🛠️ Tech Stack

*   **Framework:** Flutter (SDK ^3.12.2)
*   **State Management:** Provider
*   **Networking:** http
*   **UI/UX:** Google Fonts (Poppins), Cupertino Icons
*   **Date formatting:** intl

## ⚙️ Setup Instructions

### Prerequisites
*   Flutter SDK installed on your system.
*   The Spring Boot backend API running locally (typically on `http://localhost:8080`).

### Installation
1.  **Clone the repository:**
    ```bash
    git clone https://github.com/vantakujagadeesh/flutter-bus-booking-app.git
    cd flutter-bus-booking-app
    ```
2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Run the application:**
    ```bash
    # To run on Chrome (Web)
    flutter run -d chrome
    
    # To run on an iOS simulator (macOS only)
    flutter run -d ios
    
    # To run on an Android emulator
    flutter run -d android
    ```

## 🔌 API Integration

The app communicates with the backend via the `ApiService` class (`lib/services/api_service.dart`). It connects to `http://localhost:8080/api/bookings` by default.

*   `POST /api/bookings` - Create a new booking.
*   `GET /api/bookings?date=YYYY-MM-DD` - Get bookings for a specific date (used to determine booked seats).
*   `GET /api/bookings/boarding?date=YYYY-MM-DD` - Get the optimal boarding sequence.
*   `PUT /api/bookings/{bookingId}/board` - Mark a passenger as boarded.

## 🚀 Future Improvements

*   Implement proper state management (Provider/Riverpod) across the entire app for more complex data flows.
*   Add offline caching for scenarios with poor network connectivity.
*   Implement WebSockets for real-time seat updates when multiple conductors are using the app simultaneously.
