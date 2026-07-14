import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class BoardingScreen extends StatefulWidget {
  const BoardingScreen({super.key});

  @override
  State<BoardingScreen> createState() => _BoardingScreenState();
}

class _BoardingScreenState extends State<BoardingScreen> {
  DateTime _selectedDate = DateTime.now();
  List<dynamic> _boardingList = [];
  bool _isLoading = false;
  // local map to track boarded state per bookingId (optimistic UI)
  final Map<String, bool> _boardedStatus = {};

  String get _formattedDate => DateFormat('yyyy-MM-dd').format(_selectedDate);
  String get _displayDate => DateFormat('EEE, dd MMM yyyy').format(_selectedDate);

  @override
  void initState() {
    super.initState();
    _loadBoarding();
  }

  Future<void> _loadBoarding() async {
    setState(() {
      _isLoading = true;
      _boardingList = [];
    });
    try {
      final list = await ApiService.getBoardingSequence(_formattedDate);
      setState(() {
        _boardingList = list;
        // Sync initial boarded status from API
        _boardedStatus.clear();
        for (final b in list) {
          _boardedStatus[b['bookingId'] as String] =
              b['boarded'] as bool? ?? false;
        }
      });
    } catch (e) {
      _showSnack('Failed to load boarding: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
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
      setState(() => _selectedDate = picked);
      await _loadBoarding();
    }
  }

  Future<void> _markBoarded(String bookingId) async {
    // Optimistic UI update
    setState(() => _boardedStatus[bookingId] = true);
    try {
      await ApiService.markBoarded(bookingId);
      _showSnack('Marked as boarded!');
    } catch (e) {
      // Revert on failure
      setState(() => _boardedStatus[bookingId] = false);
      _showSnack('Failed: $e', isError: true);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildDateCard(),
                  const SizedBox(height: 16),
                  _buildStats(),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              ),
            )
          else if (_boardingList.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_rounded,
                        size: 64, color: Colors.white.withValues(alpha: 0.2)),
                    const SizedBox(height: 12),
                    Text(
                      'No bookings for $_displayDate',
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 15),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildBoardingCard(index),
                  childCount: _boardingList.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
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
              colors: [Color(0xFF00897B), Color(0xFF00695C)],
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
                    'Boarding Sequence',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Optimal boarding order',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded),
          onPressed: _loadBoarding,
          tooltip: 'Refresh',
        ),
      ],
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
          border: Border.all(color: const Color(0xFF00897B).withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                color: Color(0xFF00D8A8), size: 22),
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

  Widget _buildStats() {
    final total = _boardingList.length;
    final boarded =
        _boardedStatus.values.where((v) => v).length;
    final pending = total - boarded;

    return Row(
      children: [
        _statChip(total.toString(), 'Total', const Color(0xFF6C63FF)),
        const SizedBox(width: 10),
        _statChip(boarded.toString(), 'Boarded', const Color(0xFF00D8A8)),
        const SizedBox(width: 10),
        _statChip(pending.toString(), 'Pending', const Color(0xFFFF6B6B)),
      ],
    );
  }

  Widget _statChip(String count, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(count,
                style: TextStyle(
                    color: color, fontSize: 22, fontWeight: FontWeight.w800)),
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardingCard(int index) {
    final booking = _boardingList[index];
    final bookingId = booking['bookingId'] as String;
    final mobile = booking['mobileNumber'] as String? ?? '—';
    final seats = (booking['seats'] as List<dynamic>? ?? [])
        .map((s) => s['seatNumber'] as String)
        .toList()
      ..sort();
    final isBoarded = _boardedStatus[bookingId] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBoarded
              ? const Color(0xFF00D8A8).withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sequence number badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isBoarded
                      ? [const Color(0xFF00897B), const Color(0xFF00D8A8)]
                      : [const Color(0xFF6C63FF), const Color(0xFF3A3A8C)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: isBoarded
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 22)
                    : Text(
                        '${index + 1}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          bookingId.length > 18
                              ? '${bookingId.substring(0, 18)}…'
                              : bookingId,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11),
                        ),
                      ),
                      if (isBoarded)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00D8A8).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Boarded',
                              style: TextStyle(
                                  color: Color(0xFF00D8A8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Seat chips
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: seats
                        .map(
                          (seat) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: const Color(0xFF6C63FF)
                                      .withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              seat,
                              style: const TextStyle(
                                  color: Color(0xFFB8B5FF),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  // Mobile + call
                  Row(
                    children: [
                      const Icon(Icons.phone_android_rounded,
                          size: 14, color: Colors.white38),
                      const SizedBox(width: 4),
                      Text(mobile,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Mark Boarded button
            if (!isBoarded)
              TextButton(
                onPressed: () => _markBoarded(bookingId),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF00D8A8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(
                        color: Color(0xFF00D8A8), width: 1.5),
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.how_to_reg_rounded, size: 18),
                    SizedBox(height: 2),
                    Text('Board', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
