import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

// Seat layout: 15 rows (A-O), 4 seats per row (2 left + 2 right with aisle)
const List<String> _rows = [
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O'
];

enum SeatState { available, selected, booked }

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  final _mobileController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  DateTime _selectedDate = DateTime.now();
  final Map<String, SeatState> _seatStates = {};
  final Set<String> _selectedSeats = {};
  bool _isLoading = false;
  bool _isBookingLoading = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _loadSeats();
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String get _formattedDate => DateFormat('yyyy-MM-dd').format(_selectedDate);
  String get _displayDate => DateFormat('EEE, dd MMM yyyy').format(_selectedDate);

  Future<void> _loadSeats() async {
    setState(() => _isLoading = true);
    _selectedSeats.clear();
    try {
      final booked = await ApiService.getBookedSeats(_formattedDate);
      final Map<String, SeatState> states = {};
      for (final row in _rows) {
        for (int col = 1; col <= 4; col++) {
          final seat = '$row$col';
          states[seat] = booked.contains(seat)
              ? SeatState.booked
              : SeatState.available;
        }
      }
      setState(() => _seatStates.addAll(states));
    } catch (e) {
      _showSnack('Failed to load seats: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleSeat(String seat) {
    if (_seatStates[seat] == SeatState.booked) return;
    setState(() {
      if (_selectedSeats.contains(seat)) {
        _selectedSeats.remove(seat);
        _seatStates[seat] = SeatState.available;
      } else {
        if (_selectedSeats.length >= 6) {
          _showSnack('Max 6 seats can be selected', isError: true);
          return;
        }
        _selectedSeats.add(seat);
        _seatStates[seat] = SeatState.selected;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: const Color(0xFF6C63FF),
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedSeats.clear();
        _seatStates.clear();
      });
      await _loadSeats();
    }
  }

  Future<void> _bookSeats() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSeats.isEmpty) {
      _showSnack('Please select at least 1 seat', isError: true);
      return;
    }

    setState(() => _isBookingLoading = true);
    try {
      final result = await ApiService.createBooking(
        mobileNumber: _mobileController.text.trim(),
        travelDate: _formattedDate,
        seats: _selectedSeats.toList(),
      );
      if (mounted) {
        _showBookingSuccess(result);
        setState(() => _selectedSeats.clear());
        await _loadSeats();
      }
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isBookingLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? const Color(0xFFFF6B6B) : const Color(0xFF00D8A8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showBookingSuccess(Map<String, dynamic> booking) {
    final seats = (booking['seats'] as List<dynamic>? ?? [])
        .map((s) => s['seatNumber'] as String)
        .join(', ');
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFF00D8A8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Booking Confirmed!',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
            const SizedBox(height: 12),
            _infoRow('Booking ID', booking['bookingId'] as String? ?? '—'),
            _infoRow('Date', _displayDate),
            _infoRow('Mobile', booking['mobileNumber'] as String? ?? '—'),
            _infoRow('Seats', seats),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done',
                style: TextStyle(color: Color(0xFF6C63FF), fontSize: 16)),
          )
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ',
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDateCard(),
                    const SizedBox(height: 12),
                    _buildMobileField(),
                    const SizedBox(height: 20),
                    _buildSeatLegend(),
                    const SizedBox(height: 12),
                    _buildBusFrame(),
                    const SizedBox(height: 20),
                    _buildBookButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C63FF), Color(0xFF3A3A8C)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.directions_bus_rounded,
                      color: Colors.white, size: 32),
                  SizedBox(height: 6),
                  Text(
                    'Book Seats',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Conductor Panel',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                color: Color(0xFF6C63FF), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Travel Date',
                      style: TextStyle(color: Colors.white54, fontSize: 11)),
                  Text(
                    _displayDate,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileField() {
    return TextFormField(
      controller: _mobileController,
      keyboardType: TextInputType.phone,
      maxLength: 15,
      style: const TextStyle(color: Colors.white),
      decoration: const InputDecoration(
        labelText: 'Mobile Number',
        prefixIcon: Icon(Icons.phone_android_rounded),
        counterText: '',
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Enter mobile number';
        if (v.length < 10) return 'Minimum 10 digits required';
        return null;
      },
    );
  }

  Widget _buildSeatLegend() {
    return Row(
      children: [
        _legendItem(const Color(0xFF2E7D32), 'Available'),
        const SizedBox(width: 16),
        _legendItem(const Color(0xFF6C63FF), 'Selected'),
        const SizedBox(width: 16),
        _legendItem(const Color(0xFFB71C1C), 'Booked'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ],
    );
  }

  Widget _buildBusFrame() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          // Driver section
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_rounded, color: Color(0xFF6C63FF), size: 18),
                SizedBox(width: 6),
                Text('Driver',
                    style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ],
            ),
          ),
          // Selected seats chip
          if (_selectedSeats.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_seat_rounded,
                        color: Color(0xFF6C63FF), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Selected: ${(List<String>.from(_selectedSeats)..sort()).join(', ')}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      '${_selectedSeats.length}/6',
                      style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontWeight: FontWeight.w700,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          // Seat grid
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _rows.map((row) => _buildSeatRow(row)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSeatRow(String row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Row label
          SizedBox(
            width: 20,
            child: Text(
              row,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 8),
          // Left pair (seats 1 & 2)
          _buildSeat('$row' '1'),
          const SizedBox(width: 4),
          _buildSeat('$row' '2'),
          // Aisle
          const Expanded(
            child: Center(
              child: Text('|',
                  style: TextStyle(color: Colors.white12, fontSize: 18)),
            ),
          ),
          // Right pair (seats 3 & 4)
          _buildSeat('$row' '3'),
          const SizedBox(width: 4),
          _buildSeat('$row' '4'),
        ],
      ),
    );
  }

  Widget _buildSeat(String seat) {
    final state = _seatStates[seat] ?? SeatState.available;

    Color bg;
    Color border;
    Widget icon;

    switch (state) {
      case SeatState.available:
        bg = const Color(0xFF1B5E20).withValues(alpha: 0.5);
        border = const Color(0xFF2E7D32);
        icon = Text(seat.substring(1),
            style: const TextStyle(
                color: Color(0xFF4CAF50), fontSize: 10, fontWeight: FontWeight.w600));
        break;
      case SeatState.selected:
        bg = const Color(0xFF6C63FF).withValues(alpha: 0.6);
        border = const Color(0xFF6C63FF);
        icon = Text(seat.substring(1),
            style: const TextStyle(
                color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700));
        break;
      case SeatState.booked:
        bg = const Color(0xFFB71C1C).withValues(alpha: 0.5);
        border = const Color(0xFFB71C1C);
        icon = const Icon(Icons.close_rounded, size: 12, color: Color(0xFFEF5350));
        break;
    }

    return ScaleTransition(
      scale: state == SeatState.selected ? _pulseAnimation : AlwaysStoppedAnimation(1.0),
      child: GestureDetector(
        onTap: () => _toggleSeat(seat),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 40,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Center(child: icon),
        ),
      ),
    );
  }

  Widget _buildBookButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isBookingLoading ? null : _bookSeats,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: const Color(0xFF6C63FF),
        ),
        child: _isBookingLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.confirmation_number_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    _selectedSeats.isEmpty
                        ? 'Select Seats to Book'
                        : 'Confirm Booking (${_selectedSeats.length} seat${_selectedSeats.length > 1 ? 's' : ''})',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
      ),
    );
  }
}
