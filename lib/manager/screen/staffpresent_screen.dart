import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

/// Controller to manage the staff state
class StaffPresentController {
  final TextEditingController searchController = TextEditingController();
  final ValueNotifier<String> selectedFilter = ValueNotifier<String>('All');
  final ValueNotifier<DateTime?> selectedDate = ValueNotifier<DateTime?>(null);
  final ValueNotifier<List<Map<String, dynamic>>> filteredStaff =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  Timer? _debounce;

  final List<Map<String, dynamic>> staff = [
    {
      'name': 'Amit Sharma',
      'status': 'Present',
      'role': 'DJ',
      'date': '2025-09-20',
    },
    {
      'name': 'Priya Singh',
      'status': 'Present',
      'role': 'Assistant',
      'date': '2025-09-21',
    },
    {
      'name': 'Rohan Patel',
      'status': 'Absent',
      'role': 'Technician',
      'date': '2025-09-20',
    },
    {
      'name': 'Neha Gupta',
      'status': 'Present',
      'role': 'Manager',
      'date': '2025-09-22',
    },
  ];

  StaffPresentController() {
    searchController.addListener(_onSearchChanged);
    _filterStaff();
  }

  void dispose() {
    searchController.dispose();
    _debounce?.cancel();
    selectedFilter.dispose();
    selectedDate.dispose();
    filteredStaff.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _filterStaff();
    });
  }

  void _filterStaff() {
    String query = searchController.text.toLowerCase();
    final filter = selectedFilter.value;
    final date = selectedDate.value;

    var results = staff.where((s) {
      bool matchesQuery =
          query.isEmpty ||
          s['name'].toLowerCase().contains(query) ||
          s['role'].toLowerCase().contains(query);
      bool matchesFilter = filter == 'All' || s['status'] == filter;
      bool matchesDate =
          date == null || s['date'] == date.toIso8601String().split('T')[0];
      return matchesQuery && matchesFilter && matchesDate;
    }).toList();

    if (date != null) {
      results.sort((a, b) => a['date'].compareTo(b['date']));
    }

    filteredStaff.value = results;
  }
}

class StaffPresentScreen extends StatelessWidget {
  StaffPresentScreen({super.key});

  final StaffPresentController controller = StaffPresentController();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      controller.selectedDate.value = picked;
      controller._filterStaff();
    }
  }

  Widget _filterButton(String filter, bool isDarkMode) {
    return ValueListenableBuilder<String>(
      valueListenable: controller.selectedFilter,
      builder: (context, selected, _) {
        bool isSelected = selected == filter;
        return GestureDetector(
          onTap: () {
            controller.selectedFilter.value = filter;
            controller._filterStaff();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.redAccent
                  : (isDarkMode ? Colors.grey[700] : Colors.grey[300]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? Colors.redAccent : Colors.transparent,
                width: 1,
              ),
            ),
            child: Text(
              filter,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDarkMode ? Colors.white70 : Colors.black87),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dateFilterButton(bool isDarkMode, BuildContext context) {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: controller.selectedDate,
      builder: (context, selectedDate, _) {
        return GestureDetector(
          onTap: () => _selectDate(context),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selectedDate != null
                  ? Colors.redAccent
                  : (isDarkMode ? Colors.grey[700] : Colors.grey[300]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selectedDate != null
                    ? Colors.redAccent
                    : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: selectedDate != null
                      ? Colors.white
                      : (isDarkMode ? Colors.white70 : Colors.black87),
                ),
                const SizedBox(width: 4),
                Text(
                  selectedDate != null
                      ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
                      : 'Date',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: selectedDate != null
                        ? Colors.white
                        : (isDarkMode ? Colors.white70 : Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Staff Present',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Search Section
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: controller.searchController,
                decoration: InputDecoration(
                  hintText: 'Search by Name or Role',
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[500],
                    size: 20,
                  ),
                  suffixIcon: controller.searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: Colors.grey[500],
                            size: 20,
                          ),
                          onPressed: () {
                            controller.searchController.clear();
                            controller._filterStaff();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.grey[500],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ),

            /// Filter Options
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterButton('All', isDarkMode),
                    const SizedBox(width: 8),
                    _filterButton('Present', isDarkMode),
                    const SizedBox(width: 8),
                    _filterButton('Absent', isDarkMode),
                    const SizedBox(width: 8),
                    _dateFilterButton(isDarkMode, context),
                    ValueListenableBuilder<DateTime?>(
                      valueListenable: controller.selectedDate,
                      builder: (context, selectedDate, _) {
                        if (selectedDate == null)
                          return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: GestureDetector(
                            onTap: () {
                              controller.selectedDate.value = null;
                              controller._filterStaff();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? Colors.grey[700]
                                    : Colors.grey[300],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Clear Date',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: isDarkMode
                                      ? Colors.white70
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            /// Staff List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: controller.filteredStaff,
                builder: (context, staffList, _) {
                  if (staffList.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 48,
                            color: isDarkMode
                                ? Colors.grey[600]
                                : Colors.grey[500],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No staff found',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDarkMode
                                  ? Colors.white70
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: staffList.length,
                    itemBuilder: (context, index) {
                      final member = staffList[index];
                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: isDarkMode ? Colors.grey[850] : Colors.white,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: Icon(
                            Icons.person,
                            size: 24,
                            color: isDarkMode ? Colors.white70 : Colors.black54,
                          ),
                          title: Text(
                            member['name']!,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            '${member['role']} • ${member['status']} • ${member['date']}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDarkMode
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
