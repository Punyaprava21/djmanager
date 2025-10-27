import 'package:djmanager/manager/controller/booking_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/screen/invoice_screen.dart';
import 'package:djmanager/manager/services/bookingservice/updatebooking_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:intl/intl.dart';

class TotalPendingScreen extends StatefulWidget {
  final String initialFilter;

  const TotalPendingScreen({super.key, this.initialFilter = 'All'});

  @override
  State<TotalPendingScreen> createState() => _TotalPendingScreenState();
}

class _TotalPendingScreenState extends State<TotalPendingScreen> {
  final BookingController controller = Get.find<BookingController>();
  final TextEditingController _searchController = TextEditingController();
  final RxString _selectedFilter = 'All'.obs;
  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);
  final RxString searchQuery = ''.obs; // Reactive search query
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _selectedFilter.value = widget.initialFilter;
    _filterBookings();

    _searchController.addListener(_onSearchChanged);
    ever(_selectedFilter, (_) => _filterBookings());
    ever(_selectedDate, (_) => _filterBookings());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchQuery.value = _searchController.text.toLowerCase();
      _filterBookings();
    });
  }

  void _filterBookings() {
    String query = searchQuery.value;
    final selected = _selectedFilter.value;
    final selectedDate = _selectedDate.value;

    final filtered = controller.bookings.where((b) {
      bool matchesQuery =
          query.isEmpty ||
          (b.vehicle?.type?.toLowerCase().contains(query) ?? false) ||
          b.name.toLowerCase().contains(query) ||
          b.contactNo.contains(query) ||
          b.address.toLowerCase().contains(query);

      bool matchesFilter =
          selected == 'All' ||
          (selected == 'Pending' && b.pendingAmount > 0) ||
          (selected == 'Completed' && b.status.toLowerCase() == 'completed');

      bool matchesDate = true;
      if (selectedDate != null) {
        try {
          final bookingDate = DateFormat('MMM dd, yyyy').parse(b.date);
          matchesDate =
              bookingDate.day == selectedDate.day &&
              bookingDate.month == selectedDate.month &&
              bookingDate.year == selectedDate.year;
        } catch (e) {
          matchesDate = false;
        }
      }

      return matchesQuery && matchesFilter && matchesDate;
    }).toList();

    controller.filteredBookings.value = filtered;
  }

  Widget _filterButton(String filter) {
    return Obx(() {
      bool isSelected = _selectedFilter.value == filter;
      return GestureDetector(
        onTap: () {
          _selectedFilter.value = filter;
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.redAccent : Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.redAccent : Colors.grey[300]!,
              width: 1,
            ),
          ),
          child: Text(
            filter,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : Colors.grey[800],
            ),
          ),
        ),
      );
    });
  }

  Widget _dateFilterButton() {
    return Obx(() {
      final selectedDate = _selectedDate.value;
      return GestureDetector(
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: selectedDate ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
          );
          if (picked != null && picked != selectedDate) {
            _selectedDate.value = picked;
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selectedDate != null ? Colors.redAccent : Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selectedDate != null
                  ? Colors.redAccent
                  : Colors.grey[300]!,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.date_range,
                size: 18,
                color: selectedDate != null ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 6),
              Text(
                selectedDate != null
                    ? DateFormat('MMM dd, yyyy').format(selectedDate)
                    : 'Select Date',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: selectedDate != null ? Colors.white : Colors.grey[800],
                ),
              ),
              if (selectedDate != null) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    _selectedDate.value = null;
                  },
                  child: const Icon(Icons.clear, size: 18, color: Colors.white),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Image.asset(
            "assets/images/bhadra.png",
            width: 34,
            height: 34,
            fit: BoxFit.contain,
          ),
        ),
        title: Obx(() {
          final currentFilter = _selectedFilter.value;
          final appBarTitle = currentFilter == 'Pending'
              ? 'Pending Amount'
              : 'Total Bookings';
          return Text(
            appBarTitle,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: isDark ? Colors.white : Colors.black87,
            ),
          );
        }),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: false,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Field
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by Event, Name, or Phone',
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      size: 20,
                    ),
                    suffixIcon: Obx(
                      () => searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                searchQuery.value = '';
                                _filterBookings();
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                    filled: true,
                    fillColor: isDark ? Colors.grey[850] : Colors.white,
                    hintStyle: GoogleFonts.poppins(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[400]! : Colors.grey[600]!,
                        width: 2,
                      ),
                    ),
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                // Filter Buttons
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterButton('All'),
                      const SizedBox(width: 8),
                      _filterButton('Pending'),
                      const SizedBox(width: 8),
                      _filterButton('Completed'),
                      const SizedBox(width: 8),
                      _dateFilterButton(),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // List Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4.0,
                    vertical: 6,
                  ),
                ),
                // List - Use shrinkWrap to avoid overflow issues
                Obx(() {
                  if (controller.filteredBookings.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 60,
                              color: isDark
                                  ? Colors.grey[600]!
                                  : const Color(0xFF9CA3AF),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No bookings found',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.grey[400]!
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = controller.filteredBookings[index];
                      return BookingCard(
                        key: ValueKey(booking.id),
                        booking: booking,
                        selectedFilter: _selectedFilter.value,
                        isDark: isDark,
                        onPaymentUpdated: _filterBookings,
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// ... (Keep TotalPendingScreen and its state class unchanged)

class BookingCard extends StatefulWidget {
  final Booking booking;
  final String selectedFilter;
  final bool isDark;
  final VoidCallback? onPaymentUpdated;

  const BookingCard({
    super.key,
    required this.booking,
    required this.selectedFilter,
    required this.isDark,
    this.onPaymentUpdated,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  bool _isUpdating = false; // Loading state for update

  @override
  Widget build(BuildContext context) {
    final Color redAccent = Colors.redAccent;
    final buttonType = _getButtonType();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isDark ? Colors.grey[850] : Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: redAccent,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                "${widget.booking.date} / ${_getDayOrNight(widget.booking.startTime)}",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: widget.isDark
                    ? Colors.grey[700]!
                    : const Color(0xFFDBEAFE),
                child: Icon(
                  Icons.event,
                  color: widget.isDark ? Colors.white : const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.booking.name,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      "${widget.booking.vehicle?.type ?? 'Event'} • ${widget.booking.contactNo}",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: widget.isDark
                            ? Colors.grey[400]!
                            : const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _amountColumn("Total", '₹${widget.booking.fullAmount}'),
                _amountColumn("Advance", '₹${widget.booking.advanceAmount}'),
                _amountColumn(
                  "Due",
                  '₹${widget.booking.pendingAmount}',
                  isDue: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (buttonType.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? Colors.orange.withOpacity(0.2)
                    : Colors.orange[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange.withOpacity(0.5)),
              ),
              child: Text(
                buttonType,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange[700],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showUpdatePaymentDialog(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.grey[700]!
                          : Colors.grey[300],
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "Update Payment",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Get.to(() => InvoiceScreen(booking: widget.booking));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.grey[700]!
                          : Colors.grey[300],
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "Invoice",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getDayOrNight(String time) {
    try {
      final parts = time.split(' ');
      if (parts.length < 2) return 'Day';
      final hourStr = parts[0].split(':')[0];
      final hour = int.parse(hourStr);
      final period = parts[1];
      if (period == 'AM' && hour >= 0 && hour < 12) return 'Day';
      if (period == 'PM' && hour == 12) return 'Day';
      return 'Night';
    } catch (_) {
      return 'Day';
    }
  }

  String _getButtonType() {
    if (widget.selectedFilter == 'Pending' &&
        widget.booking.pendingAmount > 0) {
      return 'Pending';
    }
    return '';
  }
void _showUpdatePaymentDialog(BuildContext dialogContext) {
  final Color redAccent = Colors.redAccent;
  final TextEditingController advanceController = TextEditingController(
    text: widget.booking.advanceAmount.toStringAsFixed(2),
  );
  final RxDouble pendingAmount =
      RxDouble(widget.booking.pendingAmount); // Reactive pending amount

  // Update pending amount as user types
  advanceController.addListener(() {
    final advance = double.tryParse(advanceController.text) ?? 0.0;
    if (advance >= 0 && advance <= widget.booking.fullAmount) {
      pendingAmount.value = widget.booking.fullAmount - advance;
    } else {
      pendingAmount.value = widget.booking.pendingAmount; // Reset if invalid
    }
  });

  showDialog(
    context: dialogContext,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: widget.isDark ? Colors.grey[850] : Colors.white,
            title: Text(
              'Update Payment Details',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _displayField(
                    label: 'Customer Name',
                    value: widget.booking.name,
                    isDark: widget.isDark,
                  ),
                  const SizedBox(height: 16),
                  _displayField(
                    label: 'Total Amount (₹)',
                    value: '₹${widget.booking.fullAmount}',
                    isDark: widget.isDark,
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Advance Amount (₹)',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: widget.isDark
                              ? Colors.grey[400]!
                              : const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: advanceController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor:
                              widget.isDark ? Colors.grey[800] : Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: widget.isDark
                                  ? Colors.grey[700]!
                                  : const Color(0xFFE5E7EB),
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: widget.isDark
                                  ? Colors.grey[400]!
                                  : Colors.grey[600]!,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 14,
                          ),
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Obx(() => _displayField(
                        label: 'Pending Amount (₹)',
                        value: '₹${pendingAmount.value.toStringAsFixed(2)}',
                        isDark: widget.isDark,
                      )),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: widget.isDark
                        ? Colors.grey[400]!
                        : const Color(0xFF6B7280),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _isUpdating
                    ? null
                    : () async {
                        setDialogState(() => _isUpdating = true);
                        try {
                          final advanceStr = advanceController.text.trim();
                          final advance = double.tryParse(advanceStr);
                          if (advance == null || advance < 0) {
                            throw Exception(
                                'Please enter a valid advance amount');
                          }
                          if (advance > widget.booking.fullAmount) {
                            throw Exception(
                                'Advance amount cannot exceed total amount (₹${widget.booking.fullAmount.toStringAsFixed(2)})');
                          }

                          final updatedBooking =
                              await UpdateBookingService.updateBooking(
                            widget.booking.id,
                            advance,
                          );

                          if (updatedBooking != null) {
                            final controller = Get.find<BookingController>();
                            controller.updateBookingInList(updatedBooking);
                            Navigator.of(dialogContext).pop();
                            widget.onPaymentUpdated?.call();
                            Get.snackbar(
                              'Success',
                              'Payment updated successfully! New advance: ₹${updatedBooking.advanceAmount.toStringAsFixed(2)}',
                              backgroundColor: redAccent,
                              colorText: Colors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          } else {
                            throw Exception('Failed to update booking');
                          }
                        } catch (e) {
                          Get.snackbar(
                            'Error',
                            e.toString().replaceFirst('Exception: ', ''),
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        } finally {
                          if (mounted) {
                            setDialogState(() => _isUpdating = false);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: _isUpdating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(
                        'Submit',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          );
        },
      );
    },
  ).then((_) => advanceController.dispose()); // Dispose controller after dialog closes
}

  Widget _displayField({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[400]! : const Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[800] : Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? Colors.grey[700]! : const Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _amountColumn(String title, String value, {bool isDue = false}) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDue
                ? Colors.redAccent
                : (widget.isDark ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }
}