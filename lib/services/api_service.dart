import 'dart:convert';
import 'package:http/http.dart' as http;

// Change this if your backend runs on a different host/port
const String _baseUrl = 'http://localhost:8080/api/bookings';

class ApiService {
  // ─── POST /api/bookings ───────────────────────────────────────────────────
  static Future<Map<String, dynamic>> createBooking({
    required String mobileNumber,
    required String travelDate,
    required List<String> seats,
  }) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'mobileNumber': mobileNumber,
        'travelDate': travelDate,
        'seats': seats,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(response.body);
    }
  }

  // ─── GET /api/bookings?date=YYYY-MM-DD ───────────────────────────────────
  static Future<List<dynamic>> getBookings(String date) async {
    final response = await http.get(
      Uri.parse('$_baseUrl?date=$date'),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception(response.body);
    }
  }

  // ─── GET /api/bookings/boarding?date=YYYY-MM-DD ──────────────────────────
  static Future<List<dynamic>> getBoardingSequence(String date) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/boarding?date=$date'),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception(response.body);
    }
  }

  // ─── GET /api/bookings?date=YYYY-MM-DD → extract booked seat numbers ─────
  static Future<Set<String>> getBookedSeats(String date) async {
    final bookings = await getBookings(date);
    final Set<String> booked = {};
    for (final b in bookings) {
      final seats = b['seats'] as List<dynamic>? ?? [];
      for (final s in seats) {
        booked.add(s['seatNumber'] as String);
      }
    }
    return booked;
  }

  // ─── PUT /api/bookings/{bookingId}/board ─────────────────────────────────
  static Future<void> markBoarded(String bookingId) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/$bookingId/board'),
    );
    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }
}
