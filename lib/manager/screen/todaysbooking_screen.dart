import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/screen/invoice_screen.dart';
import 'package:djmanager/manager/services/bookingservice/allbooking_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingController extends GetxController {
  final AllbookingService _service = AllbookingService();
  final searchController = TextEditingController();
  final isSearching = false.obs;

  // Observable list for bookings
  final RxList<Booking> bookings = <Booking>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTodaysBookings();
  }

  // Fetch today's bookings from API
  Future<void> fetchTodaysBookings() async {
    try {
      isLoading.value = true;
      final today = DateFormat(
        'dd-MM-yyyy',
      ).format(DateTime.now()); // 27-09-2025
      final data = await _service.fetchfiltertoday();
      bookings.value = data; // Update reactively
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load today\'s bookings: $e',

        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get filtered bookings based on search query
  List<Booking> get filteredBookings {
    final query = searchController.text.trim().toLowerCase();
    var tempBookings = List<Booking>.from(bookings);

    if (query.isEmpty) return tempBookings;

    return tempBookings.where((booking) {
      final customerName = booking.name?.toLowerCase() ?? '';
      final phone = booking.contactNo?.toLowerCase() ?? '';
      final address = booking.address?.toLowerCase() ?? '';
      final time = booking.startTime?.toLowerCase() ?? '';
      return customerName.contains(query) ||
          phone.contains(query) ||
          address.contains(query) ||
          time.contains(query);
    }).toList();
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) searchController.clear();
  }

  void shareBookingList() {
    final bookingList = filteredBookings
        .map(
          (b) =>
              'Name: ${b.name}\nPhone: ${b.contactNo}\nAddress: ${b.address}\nDate: ${b.date}\nTime: ${b.startTime} - ${b.endTime}\nAmount: ₹${b.fullAmount}\n',
        )
        .join('\n');
    Share.share(
      'Today\'s Bookings:\n\n$bookingList',
      subject: 'Today\'s Bookings',
    );
  }
}

class BookingCard extends StatelessWidget {
  final Booking booking;

  const BookingCard({super.key, required this.booking});

  String _getDayOrNight(String time) {
    try {
      final hour = int.parse(time.split(':')[0]);
      final period = time.split(' ')[1];
      if (period == 'AM' && hour >= 0 && hour < 12) return 'Day';
      if (period == 'PM' && hour == 12) return 'Day';
      return 'Night';
    } catch (e) {
      return 'Day';
    }
  }

  Future<void> _launchPhoneCall(
    BuildContext context,
    String phoneNumber,
  ) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch phone call',
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        colorText: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Colors.black87,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(8),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> _launchWhatsApp(BuildContext context, String phoneNumber) async {
    final String message =
        'Hello ${booking.name ?? 'Customer'}, payment reminder for your booking on ${booking.date ?? 'N/A'} at ${booking.startTime ?? 'N/A'}. Amount: ₹${booking.fullAmount ?? '0'}.';
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}',
    );
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch WhatsApp',
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        colorText: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Colors.black87,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(8),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(20),

      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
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
                  "${booking.date ?? '27-09-2025'} / ${_getDayOrNight(booking.startTime ?? '10:00 AM')}",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "Customer name: ${booking.name ?? 'Dipti Ranjan Beura'}",
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      "Mobile number: ${booking.contactNo ?? '9668307400'}",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.phone,
                          color: Colors.green,
                          size: 20,
                        ),
                        onPressed: () => _launchPhoneCall(
                          context,
                          booking.contactNo ?? '9668307400',
                        ),
                        tooltip: 'Call Customer',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.chat,
                          color: Colors.green,
                          size: 20,
                        ),
                        onPressed: () => _launchWhatsApp(
                          context,
                          booking.contactNo ?? '9668307400',
                        ),
                        tooltip: 'Message on WhatsApp',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "Address: ${booking.address ?? 'Cuttack'}",
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _amountColumn(
                      "Amount",
                      "₹${booking.fullAmount ?? 120000}",
                      isDark,
                    ),
                  ),
                  Flexible(
                    child: _amountColumn(
                      "Advance",
                      "₹${booking.advanceAmount ?? 10000}",
                      isDark,
                    ),
                  ),
                  Flexible(
                    child: _amountColumn(
                      "Due Amount",
                      "₹${booking.pendingAmount ?? 11000}",
                      isDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () {
                  Get.to(() => InvoiceScreen(booking: booking));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Text(
                    "INVOICE",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          ],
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
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class TodaysbookingScreen extends StatelessWidget {
  final BookingController controller = Get.put(
    BookingController(),
    tag: 'TodaysBookingController',
  );

  TodaysbookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        title: Obx(
          () => controller.isSearching.value
              ? TextField(
                  controller: controller.searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search bookings...',
                    border: InputBorder.none,
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  onChanged: (_) => controller.bookings.refresh(),
                )
              : Text(
                  'Today\'s Bookings',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
        ),
        actions: [
          IconButton(
            icon: Obx(
              () => Icon(
                controller.isSearching.value ? Icons.close : Icons.search,
                color: isDark ? Colors.white : Colors.black87,
                size: 20,
              ),
            ),
            onPressed: controller.toggleSearch,
          ),
          IconButton(
            icon: Icon(
              Icons.share,
              color: isDark ? Colors.white : Colors.black87,
              size: 20,
            ),
            onPressed: controller.shareBookingList,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Stats Row
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard(
                    'Total',
                    controller.filteredBookings.length.toString(),
                    Colors.blue,
                    isDark,
                  ),
                  const SizedBox(width: 4),
                  _buildStatCard(
                    'Day',
                    controller.filteredBookings
                        .where(
                          (b) =>
                              _getDayOrNight(b.startTime ?? '10:00 AM') ==
                              'Day',
                        )
                        .length
                        .toString(),
                    Colors.green,
                    isDark,
                  ),
                  const SizedBox(width: 4),
                  _buildStatCard(
                    'Night',
                    controller.filteredBookings
                        .where(
                          (b) =>
                              _getDayOrNight(b.startTime ?? '10:00 AM') ==
                              'Night',
                        )
                        .length
                        .toString(),
                    Colors.redAccent,
                    isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            /// Booking List
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.filteredBookings.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'No bookings to display',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                );
              }
              return Column(
                children: controller.filteredBookings
                    .asMap()
                    .entries
                    .map((entry) => BookingCard(booking: entry.value))
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _getDayOrNight(String time) {
    try {
      final hour = int.parse(time.split(':')[0]);
      final period = time.split(' ')[1];
      if (period == 'AM' && hour >= 0 && hour < 12) return 'Day';
      if (period == 'PM' && hour == 12) return 'Day';
      return 'Night';
    } catch (e) {
      return 'Day';
    }
  }

  Widget _buildStatCard(String title, String value, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.1)
                  : Colors.grey.shade200,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
