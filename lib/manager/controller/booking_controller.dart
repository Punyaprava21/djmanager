import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/bookingservice/allbooking_service.dart';
import 'package:get/get.dart';

class BookingController extends GetxController {
  final AllbookingService _service = AllbookingService();

  // Observables
  var bookings = <Booking>[].obs;
  var filteredBookings = <Booking>[].obs;
  var selectedFilter = 'All'.obs;
  var selectedDate = Rxn<DateTime>();
  var searchQuery = ''.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBookings();

    // Apply filters whenever search/filter/date or bookings change
    everAll([bookings, selectedFilter, selectedDate, searchQuery], (_) {
      _applyFilters();
    });
  }

  /// Update a booking in the list reactively
  void updateBookingInList(Booking updatedBooking) {
    final index = bookings.indexWhere((b) => b.id == updatedBooking.id);
    if (index != -1) {
      bookings[index] = updatedBooking; // Update the booking
      _applyFilters(); // Reapply filters to update filteredBookings
    }
  }

  /// Get single booking by id
  Booking? getBookingById(int id) {
    try {
      return bookings.firstWhere((b) => b.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Fetch all bookings from API with proper token handling
  Future<void> fetchBookings() async {
    try {
      isLoading.value = true;
      final data = await _service
          .fetchBookings(); // token handled inside service
      bookings.value = data; // Assign new data reactively
      _applyFilters();
    } catch (e) {
      print("❌ Booking fetch error: $e");
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch bookings filtered by name from API
  Future<void> fetchBookingsByName(String? name) async {
    try {
      isLoading.value = true;
      final data = await _service.fetchfiltername(name: name);
      bookings.value = data; // Update bookings reactively
      _applyFilters();
    } catch (e) {
      print("❌ Booking fetch by name error: $e");
      Get.snackbar(
        'Error',
        'Failed to fetch bookings by name: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch bookings filtered by day shift from API
  Future<void> fetchBookingsByDay() async {
    try {
      isLoading.value = true;
      final data = await _service.fetchfilterday();
      bookings.value = data;
      _applyFilters();
    } catch (e) {
      print("❌ Booking fetch by day error: $e");
      Get.snackbar(
        'Error',
        'Failed to fetch day bookings: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void removeBookingFromList(int bookingId) {
    bookings.removeWhere((b) => b.id == bookingId);
    filterBookings(selectedFilter.value);
  }

  /// Fetch bookings filtered by night shift from API
  Future<void> fetchBookingsByNight() async {
    try {
      isLoading.value = true;
      final data = await _service.fetchfilternight();
      bookings.value = data; // Update bookings reactively
      _applyFilters();
    } catch (e) {
      print("❌ Booking fetch by night error: $e");
      Get.snackbar(
        'Error',
        'Failed to fetch night bookings: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    if (query.isNotEmpty && selectedFilter.value == 'Name') {
      fetchBookingsByName(query); // Fetch bookings by name from API
    } else if (query.isEmpty) {
      fetchBookings(); // Reset to all bookings if search is cleared
    } else {
      _applyFilters(); // Apply local filters for other cases
    }
  }

  /// Update selected filter (All, Pending, Completed, Name, Day, Night)
  void filterBookings(String filter) {
    selectedFilter.value = filter;
    switch (filter.toLowerCase()) {
      case 'name':
        if (searchQuery.value.isNotEmpty) {
          fetchBookingsByName(searchQuery.value); // Use current search query
        } else {
          fetchBookings(); // Default to all if no search query
        }
        break;
      case 'day':
        fetchBookingsByDay();
        break;
      case 'night':
        fetchBookingsByNight();
        break;
      case 'pending':
      case 'completed':
        fetchBookings(); // Fetch all to apply local status filter
        break;
      default:
        fetchBookings(); // Fetch all for 'All' filter
    }
  }

  /// Update selected date for filtering
  void setSelectedDate(DateTime? date) => selectedDate.value = date;

  /// Apply search, status, and date filters
  void _applyFilters() {
    var temp = bookings.toList();

    // Status filter
    if (selectedFilter.value != 'All' &&
        ['Pending', 'Completed'].contains(selectedFilter.value)) {
      temp = temp
          .where(
            (b) => b.status.toLowerCase() == selectedFilter.value.toLowerCase(),
          )
          .toList();
    }

    // Date filter
    if (selectedDate.value != null) {
      final selected =
          "${selectedDate.value!.day}-${selectedDate.value!.month}-${selectedDate.value!.year}";
      temp = temp.where((b) => b.date == selected).toList();
    }

    // Search filter (local refinement if not using Name filter)
    if (searchQuery.value.isNotEmpty && selectedFilter.value != 'Name') {
      final query = searchQuery.value.toLowerCase();
      temp = temp
          .where(
            (b) =>
                b.name.toLowerCase().contains(query) ||
                b.contactNo.toLowerCase().contains(query) ||
                b.address.toLowerCase().contains(query),
          )
          .toList();
    }

    filteredBookings.value = temp;
  }

  /// Add a new booking and refresh filters
  void addNewBooking(Booking booking) {
    bookings.insert(0, booking); // Add at top
    _applyFilters();
  }
}
