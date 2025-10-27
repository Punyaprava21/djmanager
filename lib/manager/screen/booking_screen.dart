import 'package:djmanager/manager/controller/booking_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/screen/addbooking_screen.dart';
import 'package:djmanager/manager/screen/editbooking_screen.dart';
import 'package:djmanager/manager/screen/invoice_screen.dart';
import 'package:djmanager/manager/screen/updatepayment_screen.dart';
import 'package:djmanager/manager/services/bookingservice/deletebooking_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingScreen extends StatelessWidget {
  final BookingController controller = Get.put(BookingController());
  final TextEditingController _searchController = TextEditingController();
  final String? initialFilter;

  BookingScreen({super.key, this.initialFilter});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Set initial filter if provided (e.g., from MetricCard navigation)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (initialFilter != null && initialFilter!.isNotEmpty) {
        controller.filterBookings(initialFilter!);
      }
    });

    // Listen to search input changes
    _searchController.addListener(() {
      controller.setSearchQuery(_searchController.text);
    });

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Bookings",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Field
              Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => controller.setSearchQuery(val),
                  decoration: InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.white10,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    hintText: 'Search by Name, Phone, or Address',
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      size: 20,
                    ),
                    filled: true,
                    fillColor: isDark ? Colors.grey[850] : Colors.white,
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 8,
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
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.normal,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              // Stats Row
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statCard(
                      "Total",
                      controller.bookings.length.toString(),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                    _statCard(
                      "Pending",
                      controller.bookings
                          .where((b) => b.status.toLowerCase() == 'pending')
                          .length
                          .toString(),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                    _statCard(
                      "Completed",
                      controller.bookings
                          .where((b) => b.status.toLowerCase() == 'completed')
                          .length
                          .toString(),
                      isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Filter Buttons
              Obx(
                () => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterButton(
                        "All",
                        controller.selectedFilter.value == 'All',
                        isDark,
                        () => controller.filterBookings("All"),
                      ),
                      const SizedBox(width: 8),
                      _filterButton(
                        "Pending",
                        controller.selectedFilter.value == 'Pending',
                        isDark,
                        () => controller.filterBookings("Pending"),
                      ),
                      const SizedBox(width: 8),
                      _filterButton(
                        "Completed",
                        controller.selectedFilter.value == 'Completed',
                        isDark,
                        () => controller.filterBookings("Completed"),
                      ),
                      const SizedBox(width: 8),
                      _filterButton(
                        "Name",
                        controller.selectedFilter.value == 'Name',
                        isDark,
                        () => controller.filterBookings("Name"),
                      ),
                      const SizedBox(width: 8),
                      _filterButton(
                        "Day",
                        controller.selectedFilter.value == 'Day',
                        isDark,
                        () => controller.filterBookings("Day"),
                      ),
                      const SizedBox(width: 8),
                      _filterButton(
                        "Night",
                        controller.selectedFilter.value == 'Night',
                        isDark,
                        () => controller.filterBookings("Night"),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Booking List
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.filteredBookings.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        "No bookings to display",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: List.generate(controller.filteredBookings.length, (
                    index,
                  ) {
                    final Booking booking = controller.filteredBookings[index];
                    return BookingCard(
                      booking: booking,
                      currentFilter: controller.selectedFilter.value,
                    );
                  }),
                );
              }),
              const SizedBox(height: 400),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.add),
        label: Text(
          "Add Booking",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        onPressed: () {
          Get.to(() => AddBookingScreen());
        },
      ),
    );
  }

  Widget _statCard(String title, String value, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : Colors.grey.shade200,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.redAccent,
              ),
            ),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterButton(
    String text,
    bool isSelected,
    bool isDark,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.redAccent
              : (isDark ? Colors.grey[850] : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Colors.redAccent
                : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
            width: 1,
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final Booking booking;
  final String currentFilter;

  BookingCard({super.key, required this.booking, required this.currentFilter});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showUpdatePayment = currentFilter == 'Pending';

    return GestureDetector(
      onTap: () {
        Get.to(() => BookingDetailScreen(booking: booking));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Text(
                  "${booking.date} / ${booking.shift}",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _infoText("Customer name: ${booking.name}", isDark),
            _infoText("Mobile number: ${booking.contactNo}", isDark),
            _infoText("Address: ${booking.address}", isDark),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _amountColumn(
                    "Amount",
                    booking.fullAmount.toString(),
                    isDark,
                  ),
                  _amountColumn(
                    "Advance",
                    booking.advanceAmount.toString(),
                    isDark,
                  ),
                  _amountColumn(
                    "Due Amount",
                    booking.pendingAmount.toString(),
                    isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Buttons Row - Conditional based on current filter
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 12),
            //   child: Row(
            //     children: [
            //       Expanded(
            //         child: GestureDetector(
            //           onTap: () {
            //             if (booking.invoice != null) {
            //               Get.to(() => InvoiceScreen(booking: booking));
            //             } else {
            //               Get.snackbar(
            //                 "Error",
            //                 "No invoice available for this booking",
            //                 backgroundColor: isDark
            //                     ? Colors.grey[800]
            //                     : Colors.white,
            //                 colorText: isDark ? Colors.white : Colors.black87,
            //                 snackPosition: SnackPosition.BOTTOM,
            //               );
            //             }
            //           },
            //           child: _button("Invoice", isDark),
            //         ),
            //       ),
            //       const SizedBox(width: 18),
            //       Expanded(
            //         child: GestureDetector(
            //           onTap: showUpdatePayment
            //               ? () async {
            //                   // Navigate to EditBookingScreen for payment update
            //                   final updatedBooking = await Get.to<Booking>(
            //                     () => UpdatePaymentScreen(booking: booking),
            //                   );
            //                   if (updatedBooking != null) {
            //                     // Optionally refresh the list
            //                     final controller =
            //                         Get.find<BookingController>();
            //                     controller.updateBookingInList(updatedBooking);
            //                   }
            //                 }
            //               : () {
            //                   Get.to(
            //                     () => UpdatePaymentScreen(booking: booking),
            //                   );
            //                 },
            //           child: _button(
            //             showUpdatePayment ? "Update Payment" : '',
            //             isDark,
            //             color: showUpdatePayment ? Colors.orange[600] : null,
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: showUpdatePayment
                  ? Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (booking.invoice != null) {
                                Get.to(() => InvoiceScreen(booking: booking));
                              } else {
                                Get.snackbar(
                                  "Error",
                                  "No invoice available for this booking",
                                  backgroundColor: isDark
                                      ? Colors.grey[800]
                                      : Colors.white,
                                  colorText: isDark
                                      ? Colors.white
                                      : Colors.black87,
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              }
                            },
                            child: _button("Invoice", isDark),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final updatedBooking = await Get.to<Booking>(
                                () => UpdatePaymentScreen(booking: booking),
                              );
                              if (updatedBooking != null) {
                                final controller =
                                    Get.find<BookingController>();
                                controller.updateBookingInList(updatedBooking);
                              }
                            },
                            child: _button(
                              "Update Payment",
                              isDark,
                              color: Colors.orange[600],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: GestureDetector(
                        onTap: () {
                          if (booking.invoice != null) {
                            Get.to(() => InvoiceScreen(booking: booking));
                          } else {
                            Get.snackbar(
                              "Error",
                              "No invoice available for this booking",
                              backgroundColor: isDark
                                  ? Colors.grey[800]
                                  : Colors.white,
                              colorText: isDark ? Colors.white : Colors.black87,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        },
                        child: SizedBox(
                          width: 150,
                          child: _button("Invoice", isDark),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoText(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _amountColumn(String title, String value, bool isDark) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _button(String text, bool isDark, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color ?? (isDark ? Colors.grey[700] : Colors.grey[300]),
        borderRadius: const BorderRadius.only(topRight: Radius.circular(20)),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color != null
                ? Colors.white
                : (isDark ? Colors.white : Colors.black87),
          ),
        ),
      ),
    );
  }
}

class BookingDetailScreen extends StatelessWidget {
  final Booking booking;

  const BookingDetailScreen({super.key, required this.booking});

  void _showPaymentReminderDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          "Payment Reminder Actions",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Pending: ₹${booking.pendingAmount}",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Choose an action for ${booking.name}:",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Get.back();
              final phone = booking.contactNo;
              if (phone.isNotEmpty) {
                final smsUri = Uri.parse(
                  'sms:$phone?body=Hello, this is a payment reminder.',
                );
                if (await canLaunchUrl(smsUri)) {
                  await launchUrl(smsUri);
                } else {
                  Get.snackbar(
                    "Error",
                    "Cannot open SMS app",
                    backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                    colorText: isDark ? Colors.white : Colors.black87,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              }
            },
            child: Text(
              "WhatsApp SMS",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              final email = booking.email ?? '';
              if (email.isNotEmpty) {
                final emailUri = Uri(
                  scheme: 'mailto',
                  path: email,
                  queryParameters: {
                    'subject': 'Payment Reminder',
                    'body':
                        'Hello ${booking.name},\nThis is a reminder for your pending payment of ₹${booking.pendingAmount}.',
                  },
                );
                if (await canLaunchUrl(emailUri)) {
                  await launchUrl(emailUri);
                } else {
                  Get.snackbar(
                    "Error",
                    "Cannot open email app",
                    backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                    colorText: isDark ? Colors.white : Colors.black87,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              } else {
                Get.snackbar(
                  "Error",
                  "No email found for this customer",
                  backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                  colorText: isDark ? Colors.white : Colors.black87,
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            child: Text(
              "Send Email",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchWhatsApp(String phoneNumber, BuildContext context) async {
    final url =
        'https://wa.me/$phoneNumber?text=Hi,%20regarding%20your%20booking%20payment%20of%20₹${booking.pendingAmount}';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      Get.snackbar(
        "Error",
        "Could not open WhatsApp. Please check your connection or app installation.",
        backgroundColor: isDark ? Colors.grey[800] : Colors.white,
        colorText: isDark ? Colors.white : Colors.black87,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> _launchCall(String phoneNumber, BuildContext context) async {
    final url = 'tel:$phoneNumber';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      Get.snackbar(
        "Error",
        "Could not initiate call. Please check your connection or phone settings.",
        backgroundColor: isDark ? Colors.grey[800] : Colors.white,
        colorText: isDark ? Colors.white : Colors.black87,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          "Delete Booking",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          "Are you sure you want to delete this booking for ${booking.name}?",
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isDark ? Colors.grey[400] : Colors.grey[700],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              "Cancel",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              try {
                final controller = Get.find<BookingController>();
                await DeleteBookingService().deleteBooking(booking.id);
                controller.removeBookingFromList(booking.id);
                Get.back(); // Close dialog
                Get.back(); // Navigate back to previous screen
                Get.snackbar(
                  "Success",
                  "Booking deleted successfully",
                  backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                  colorText: isDark ? Colors.white : Colors.black87,
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(12),
                  borderRadius: 8,
                  duration: const Duration(seconds: 2),
                );
              } catch (e) {
                Get.snackbar(
                  "Error",
                  "Failed to delete booking: $e",
                  backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                  colorText: isDark ? Colors.white : Colors.black87,
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(12),
                  borderRadius: 8,
                  duration: const Duration(seconds: 3),
                );
              }
            },
            child: Text(
              "Delete",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Image.asset(
            "assets/images/bhadra.png",
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          "Booking Details",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () async {
              final updatedBooking = await Get.to<Booking>(
                () => EditBookingScreen(booking: booking),
              );
              if (updatedBooking != null) {
                final controller = Get.find<BookingController>();
                controller.updateBookingInList(updatedBooking);
              }
            },
            icon: const Icon(Icons.edit, color: Colors.redAccent, size: 22),
            tooltip: "Edit Booking",
          ),
          const SizedBox(width: 5),
          IconButton(
            onPressed: () => _showDeleteConfirmationDialog(context),
            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 22),
            tooltip: "Delete Booking",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(isDark, context),
            const SizedBox(height: 16),
            _sectionTitle("Customer Details", isDark),
            _buildCustomerCard(isDark, context),
            const SizedBox(height: 16),
            _sectionTitle("Trip Details", isDark),
            _buildTripCard(isDark, context),
            const SizedBox(height: 16),
            _sectionTitle("Payment Summary", isDark),
            _buildPaymentCard(isDark),
            const SizedBox(height: 16),
            _sectionTitle("Notes", isDark),
            _buildDescriptionCard(isDark),
            SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          60,
        ), // 👈 bottom gap 30px
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          onPressed: () {
            if (booking.invoice != null) {
              Get.to(() => InvoiceScreen(booking: booking));
            }
          },
          child: Text(
            "View Invoice",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey[300] : Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(booking.status).withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: _getStatusColor(booking.status).withOpacity(0.1),
            child: Icon(
              _getEventIcon(booking.vehicle?.type),
              color: _getStatusColor(booking.status),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.name,
                  maxLines: 1,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  booking.vehicle?.type ?? 'N/A',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showPaymentReminderDialog(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Text(
                "Payment Reminder",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange[700],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(bool isDark, BuildContext context) {
    final phone = booking.contactNo;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.15) : Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _detailRow(Icons.person, "Name", booking.name, isDark),
          _divider(),
          _detailRow(
            Icons.phone,
            "Phone",
            phone,
            isDark,
            trailing: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.call, size: 18, color: Colors.blue),
                  onPressed: () =>
                      _launchCall(phone.replaceAll(' ', ''), context),
                  tooltip: "Call Customer",
                ),
                IconButton(
                  icon: const Icon(
                    Icons.message,
                    size: 18,
                    color: Colors.green,
                  ),
                  onPressed: () =>
                      _launchWhatsApp(phone.replaceAll(' ', ''), context),
                  tooltip: "Message on WhatsApp",
                ),
              ],
            ),
          ),
          _divider(),
          _detailRow(Icons.home, "Address", booking.address, isDark),
        ],
      ),
    );
  }

  Widget _buildTripCard(bool isDark, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.15) : Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _detailRow(
            Icons.directions_car,
            "Vehicle Type",
            booking.vehicle?.type ?? 'N/A',
            isDark,
          ),
          _divider(),
          GestureDetector(
            onTap: booking.status.toLowerCase() == 'confirmed'
                ? () => _showPaymentReminderDialog(context)
                : null,
            child: _detailRow(
              Icons.info,
              "Status",
              booking.status.toLowerCase() == 'confirmed'
                  ? 'Payment Reminder'
                  : booking.status,
              isDark,
            ),
          ),
          _divider(),
          _detailRow(Icons.calendar_today, "Date", booking.date, isDark),
          _divider(),
          _detailRow(
            Icons.access_time,
            "Time",
            "${booking.startTime} - ${booking.endTime}",
            isDark,
          ),
          _divider(),
          _detailRow(
            Icons.location_on,
            "Starting Place",
            booking.startingPlace,
            isDark,
          ),
          _divider(),
          _detailRow(Icons.flag, "Ending Place", booking.endingPlace, isDark),
          _divider(),
          _detailRow(Icons.play_arrow, "Start Time", booking.startTime, isDark),
          _divider(),
          _detailRow(Icons.stop, "End Time", booking.endTime, isDark),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.15) : Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _detailRow(
            Icons.money,
            "Full Amount",
            "₹${booking.fullAmount}",
            isDark,
            valueColor: Colors.redAccent,
          ),
          _divider(),
          _detailRow(
            Icons.account_balance_wallet,
            "Advance",
            "₹${booking.advanceAmount}",
            isDark,
            valueColor: Colors.green,
          ),
          _divider(),
          _detailRow(
            Icons.pending_actions,
            "Pending",
            "₹${booking.pendingAmount}",
            isDark,
            valueColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.15) : Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Description",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            booking.description?.isEmpty ?? true
                ? "No description provided"
                : booking.description!,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String title,
    String value,
    bool isDark, {
    Color? valueColor,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    value,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          valueColor ??
                          (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(height: 1, thickness: 0.5, color: Colors.grey[300]);
  }

  IconData _getEventIcon(String? vehicleType) {
    switch (vehicleType?.toLowerCase()) {
      case 'sedan':
        return Icons.directions_car;
      case 'suv':
        return Icons.directions_car_filled;
      case 'van':
        return Icons.airport_shuttle;
      case 'truck':
        return Icons.local_shipping;
      default:
        return Icons.directions_car;
    }
  }

  Color _getStatusColor(String? status) {
    if (status?.toLowerCase() == 'payment reminder') return Colors.orange;
    switch (status?.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.redAccent;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
