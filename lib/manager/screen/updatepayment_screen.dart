import 'package:djmanager/manager/controller/updatepaymentpending_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class UpdatePaymentScreen extends StatelessWidget {
  final Booking booking;
  final UpdatePaymentController controller = Get.put(UpdatePaymentController());

  UpdatePaymentScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.setBooking(booking);
    });

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Update Payment',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: isTablet ? 18 : 16,
            color: isDark ? Colors.white : Colors.grey[900],
          ),
        ),
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.grey[900],
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDark ? Colors.grey[800] : Colors.grey[200],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 16 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    'Customer Details',
                    isDark,
                    isTablet,
                    _buildCustomerDetails(isDark, isTablet),
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    'Payment Mode',
                    isDark,
                    isTablet,
                    _buildPaymentModeSection(isDark, isTablet),
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    'Bill Summary',
                    isDark,
                    isTablet,
                    _buildBillSummary(isDark, isTablet),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(isTablet ? 16 : 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isSaving.value
                        ? null
                        : () => controller.savePayment(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: isDark
                          ? Colors.grey[800]
                          : Colors.grey[300],
                      elevation: 2,
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 12 : 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: controller.isSaving.value
                        ? SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: isTablet ? 20 : 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Save Payment',
                                style: GoogleFonts.poppins(
                                  fontSize: isTablet ? 14 : 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    String title,
    bool isDark,
    bool isTablet,
    Widget child,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 16 : 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: isTablet ? 14 : 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.grey[900],
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildCustomerDetails(bool isDark, bool isTablet) {
    return Obx(
      () => controller.booking.value == null
          ? Center(
              child: Text(
                'No booking data available',
                style: GoogleFonts.poppins(
                  fontSize: isTablet ? 14 : 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            )
          : Column(
              children: [
                _detailRow(
                  Icons.person_outline,
                  'Name',
                  controller.booking.value!.name,
                  isDark,
                  isTablet,
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.phone_outlined,
                  'Phone',
                  controller.booking.value!.contactNo,
                  isDark,
                  isTablet,
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.location_on_outlined,
                  'Address',
                  controller.booking.value!.address,
                  isDark,
                  isTablet,
                ),
              ],
            ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
    bool isDark,
    bool isTablet,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: isTablet ? 18 : 16, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: isTablet ? 12 : 11,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isNotEmpty ? value : 'N/A',
                style: GoogleFonts.poppins(
                  fontSize: isTablet ? 14 : 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.grey[900],
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentModeSection(bool isDark, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _buildModeChip('Cash', Icons.money, isDark, isTablet),
            _buildModeChip('UPI', Icons.payment, isDark, isTablet),
            _buildModeChip(
              'Bank Transfer',
              Icons.account_balance,
              isDark,
              isTablet,
            ),
            _buildModeChip('Card', Icons.credit_card, isDark, isTablet),
            _buildModeChip(
              'Pending',
              Icons.account_balance_wallet,
              isDark,
              isTablet,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: controller.selectedPaymentModes.entries.map((entry) {
              final mode = entry.key;
              final amount = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextFormField(
                  initialValue: amount,
                  onChanged: (value) => controller.updateAmount(mode, value),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  enabled: mode != 'Pending' && !controller.isSaving.value,
                  readOnly: mode == 'Pending',
                  decoration: InputDecoration(
                    labelText: '$mode Amount',
                    labelStyle: GoogleFonts.poppins(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: isTablet ? 12 : 11,
                    ),
                    prefixText: '₹ ',
                    prefixStyle: GoogleFonts.poppins(
                      fontSize: isTablet ? 14 : 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                    ),
                    filled: true,
                    fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Colors.redAccent,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: isTablet ? 14 : 12,
                    ),
                  ),
                  style: GoogleFonts.poppins(
                    color: isDark ? Colors.white : Colors.grey[900],
                    fontSize: isTablet ? 14 : 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildModeChip(
    String label,
    IconData icon,
    bool isDark,
    bool isTablet,
  ) {
    return Obx(
      () => InkWell(
        onTap: label == 'Pending'
            ? null
            : () => controller.togglePaymentMode(label),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 12 : 10,
            vertical: isTablet ? 10 : 8,
          ),
          decoration: BoxDecoration(
            color: controller.selectedPaymentModes.containsKey(label)
                ? Colors.redAccent
                : (isDark ? Colors.grey[800] : Colors.grey[100]),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: controller.selectedPaymentModes.containsKey(label)
                  ? Colors.redAccent
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: isTablet ? 18 : 16,
                color: controller.selectedPaymentModes.containsKey(label)
                    ? Colors.white
                    : (isDark ? Colors.grey[400] : Colors.grey[600]),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: isTablet ? 12 : 11,
                  fontWeight: controller.selectedPaymentModes.containsKey(label)
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: controller.selectedPaymentModes.containsKey(label)
                      ? Colors.white
                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillSummary(bool isDark, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 12 : 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', controller.subtotal, isDark, isTablet),
          const SizedBox(height: 8),
          _summaryRow(
            'Total Amount',
            controller.totalAmount,
            isDark,
            isTablet,
            isBold: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(
              color: isDark ? Colors.grey[700] : Colors.grey[300],
              thickness: 1,
            ),
          ),
          _summaryRow(
            'Payment Breakdown',
            controller.paymentBreakdown,
            isDark,
            isTablet,
            color: Colors.green[600],
          ),
          const SizedBox(height: 8),
          _summaryRow(
            'Balance by Credit',
            controller.balanceCredit,
            isDark,
            isTablet,
            color: Colors.redAccent[600],
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    RxDouble value,
    bool isDark,
    bool isTablet, {
    Color? color,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isTablet ? 13 : 12,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
        Obx(
          () => Text(
            '₹${value.value.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: isTablet ? 14 : 13,
              color: color ?? (isDark ? Colors.white : Colors.grey[900]),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}