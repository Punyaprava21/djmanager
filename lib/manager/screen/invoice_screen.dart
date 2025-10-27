import 'dart:io';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';

class InvoiceScreen extends StatelessWidget {
  final Booking booking;

  const InvoiceScreen({super.key, required this.booking});

  // Responsive breakpoints
  bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 768;
  bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1024;
  bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 768;

  // Responsive padding
  EdgeInsets getResponsivePadding(BuildContext context) {
    if (isDesktop(context)) return const EdgeInsets.all(40);
    if (isTablet(context)) return const EdgeInsets.all(24);
    return const EdgeInsets.all(16);
  }

  // Responsive font sizes
  double getHeaderFontSize(BuildContext context) {
    if (isDesktop(context)) return 24;
    if (isTablet(context)) return 22;
    return 20;
  }

  double getTitleFontSize(BuildContext context) {
    if (isDesktop(context)) return 28;
    if (isTablet(context)) return 24;
    return 20;
  }

  Future<void> _generateInvoicePDF(BuildContext context) async {
    final pdf = pw.Document();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Load logo image
    final logoImage = pw.MemoryImage(
      (await rootBundle.load('assets/images/bhadra.png')).buffer.asUint8List(),
    );

    // Format date
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    final invoiceDate =
        booking.invoice?.issueDate ?? dateFormatter.format(DateTime.now());

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Image(logoImage, width: 100, height: 50),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'SAI BHADRANEE MUSIC',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'bhadraneemusic.com',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      '+91-9124916380 / 6291342071',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Bhadrak, Odisha - 756100',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 30),
            pw.Center(
              child: pw.Text(
                'INVOICE',
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Divider(height: 20, thickness: 2),
            // Invoice Info
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Invoice No: ${booking.invoice?.invoiceNo ?? 'INV-${booking.id}'}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Date: $invoiceDate',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Total Amount: ₹${booking.fullAmount}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            // Booking Details Table
            pw.Table.fromTextArray(
              headers: ['Field', 'Details'],
              data: [
                ['Customer Name', booking.name],
                ['Customer Address', booking.address],
                ['Customer Contact', booking.contactNo],
                ['Vehicle Type', booking.vehicle?.type ?? 'N/A'],
                ['Starting Place', booking.startingPlace],
                ['Ending Place', booking.endingPlace],
                ['Start Time', booking.startTime],
                ['End Time', booking.endTime],
                ['Date', booking.date],
                ['Shift', booking.shift],
              ],
              headerStyle: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 11),
              border: pw.TableBorder.all(width: 1),
              cellAlignment: pw.Alignment.centerLeft,
              cellPadding: const pw.EdgeInsets.all(8),
            ),
            pw.SizedBox(height: 20),
            // Payment Summary Table
            pw.Table.fromTextArray(
              headers: ['Particulars', 'Amount'],
              data: [
                ['Full Amount', '₹${booking.fullAmount}'],
                ['Advance Amount', '₹${booking.advanceAmount}'],
                ['Pending Amount', '₹${booking.pendingAmount}'],
              ],
              headerStyle: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 11),
              border: pw.TableBorder.all(width: 1),
              cellAlignment: pw.Alignment.centerRight,
              headerAlignment: pw.Alignment.centerLeft,
              cellPadding: const pw.EdgeInsets.all(8),
            ),
            pw.SizedBox(height: 30),
            // Footer
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Authorized Signature',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Container(
                  height: 50,
                  width: 120,
                  decoration: pw.BoxDecoration(border: pw.Border.all()),
                  child: pw.Center(
                    child: pw.Text(
                      'Signature',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Center(child: pw.Text('Love of People | Trust of People')),
          ],
        ),
      ),
    );

    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/invoice_${booking.invoice?.invoiceNo ?? 'INV-${booking.id}'}.pdf',
      );
      await file.writeAsBytes(await pdf.save());
      if (await file.exists()) {
        await OpenFilex.open(file.path);
        await Share.shareXFiles(
          [XFile(file.path)],
          text:
              'Check out this invoice for Invoice No: ${booking.invoice?.invoiceNo ?? 'INV-${booking.id}'} - Total Amount: ₹${booking.fullAmount}',
          subject: 'Invoice from SAI BHADRANEE MUSIC',
        );
        Get.snackbar(
          'Success',
          'Invoice generated and shared successfully!',
          backgroundColor: isDark ? Colors.grey[800] : Colors.green[100],
          colorText: isDark ? Colors.white : Colors.black87,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(10),
          borderRadius: 8,
        );
      } else {
        throw Exception('Generated PDF file not found');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to generate or share invoice: $e',
        backgroundColor: isDark ? Colors.grey[800] : Colors.red[100],
        colorText: isDark ? Colors.white : Colors.black87,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(10),
        borderRadius: 8,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    final invoiceDate =
        booking.invoice?.issueDate ?? dateFormatter.format(DateTime.now());
    final screenWidth = MediaQuery.of(context).size.width;
    final invoiceNumber = booking.invoice?.invoiceNo ?? 'INV-${booking.id}';

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1A1A1A)
          : const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: true,
        title: Tooltip(
          message: 'Invoice #$invoiceNumber',
          child: Text(
            'Invoice #$invoiceNumber',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18, // ✅ Fixed at 18 — normal readable size
              color: isDark ? Colors.white : Colors.black87,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 22),
          onPressed: () => Get.back(),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: isMobile(context) ? 8 : 16),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(isMobile(context) ? 6 : 8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.share_outlined,
                  size: isMobile(context) ? 18 : 20,
                  color: Colors.blue.shade600,
                ),
              ),
              onPressed: () => _generateInvoicePDF(context),
              tooltip: 'Share Invoice',
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: getResponsivePadding(context),
        child: Center(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isDesktop(context) ? 900 : double.infinity,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              borderRadius: BorderRadius.circular(isMobile(context) ? 8 : 12),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.1),
                  blurRadius: isMobile(context) ? 10 : 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(isMobile(context) ? 20 : 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Responsive Header Section
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 600) {
                        // Mobile Layout - Stack vertically
                        return Column(
                          children: [
                            // Logo Section
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey[800]
                                    : Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.asset(
                                'assets/images/bhadra.png',
                                width: 80,
                                height: 50,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Company Info Section
                            Column(
                              children: [
                                Text(
                                  'SAI BHADRANEE MUSIC',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFE53E3E),
                                    letterSpacing: 0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'bhadraneemusic.com',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.blue.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),

                                Text(
                                  'Bhadrak, Odisha - 756100',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700],
                                    fontWeight: FontWeight.w400,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ],
                        );
                      } else {
                        // Tablet/Desktop Layout - Side by side
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Logo Section
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey[800]
                                    : Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.asset(
                                'assets/images/bhadra.png',
                                width: 80,
                                height: 50,
                                fit: BoxFit.contain,
                              ),
                            ),
                            // Company Info Section
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(left: 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'SAI BHADRANEE MUSIC',
                                        style: GoogleFonts.inter(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFFE53E3E),
                                          letterSpacing: 0.5,
                                        ),
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'bhadraneemusic.com',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Colors.blue.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '+91-9124916380 / 6291342071',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: isDark
                                            ? Colors.grey[300]
                                            : Colors.grey[700],
                                        fontWeight: FontWeight.w400,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Bhadrak, Odisha - 756100',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: isDark
                                            ? Colors.grey[300]
                                            : Colors.grey[700],
                                        fontWeight: FontWeight.w400,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                    },
                  ),

                  SizedBox(height: isMobile(context) ? 30 : 40),

                  // Invoice Title
                  Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile(context) ? 16 : 24,
                        vertical: isMobile(context) ? 8 : 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'INVOICE',
                        style: GoogleFonts.inter(
                          fontSize: getTitleFontSize(context),
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: isMobile(context) ? 20 : 30),

                  // Responsive Invoice Details Section
                  Container(
                    padding: EdgeInsets.all(isMobile(context) ? 16 : 20),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[850] : Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 500) {
                          // Mobile Layout - Stack vertically
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Invoice Details',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Invoice No: $invoiceNumber',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFE53E3E),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Date: $invoiceDate',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.green.shade200,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'Total Amount',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₹${booking.fullAmount}',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        } else {
                          // Tablet/Desktop Layout - Side by side
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Invoice Details',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? Colors.grey[300]
                                            : Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Invoice No: $invoiceNumber',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFFE53E3E),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Date: $invoiceDate',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.grey[400]
                                            : Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.green.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Total Amount',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₹${booking.fullAmount}',
                                      style: GoogleFonts.inter(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                  ),

                  SizedBox(height: isMobile(context) ? 20 : 30),

                  // Booking Details Section
                  Text(
                    'Booking Details',
                    style: GoogleFonts.inter(
                      fontSize: isMobile(context) ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE53E3E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Responsive Table for Booking Details
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 600) {
                        // Mobile Layout - Card style
                        return Column(
                          children:
                              [
                                    ['Customer Name', booking.name],
                                    ['Customer Address', booking.address],
                                    ['Customer Contact', booking.contactNo],
                                    [
                                      'Vehicle Type',
                                      booking.vehicle?.type ?? 'N/A',
                                    ],
                                    ['Starting Place', booking.startingPlace],
                                    ['Ending Place', booking.endingPlace],
                                    ['Start Time', booking.startTime],
                                    ['End Time', booking.endTime],
                                    ['Date', booking.date],
                                    ['Shift', booking.shift],
                                  ]
                                  .map(
                                    (row) => Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.grey[850]
                                            : Colors.grey[50],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isDark
                                              ? Colors.grey[700]!
                                              : Colors.grey[200]!,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              row[0],
                                              style: GoogleFonts.inter(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? Colors.grey[300]
                                                    : Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              row[1],
                                              style: GoogleFonts.inter(
                                                fontSize: 13,
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                        );
                      } else {
                        // Tablet/Desktop Layout - Table style
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[600]!
                                  : Colors.grey[300]!,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Table(
                            columnWidths: const {
                              0: FlexColumnWidth(2),
                              1: FlexColumnWidth(3),
                            },
                            children: [
                              // Header Row
                              TableRow(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100],
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'Field',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'Details',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Data Rows
                              ...([
                                ['Customer Name', booking.name],
                                ['Customer Address', booking.address],
                                ['Customer Contact', booking.contactNo],
                                [
                                  'Vehicle Type',
                                  booking.vehicle?.type ?? 'N/A',
                                ],
                                ['Starting Place', booking.startingPlace],
                                ['Ending Place', booking.endingPlace],
                                ['Start Time', booking.startTime],
                                ['End Time', booking.endTime],
                                ['Date', booking.date],
                                ['Shift', booking.shift],
                              ].asMap().entries.map((entry) {
                                final index = entry.key;
                                final row = entry.value;
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color: index % 2 == 0
                                        ? (isDark
                                              ? Colors.grey[850]
                                              : Colors.white)
                                        : (isDark
                                              ? Colors.grey[800]
                                              : Colors.grey[50]),
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        row[0],
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: isDark
                                              ? Colors.grey[300]
                                              : Colors.grey[700],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        row[1],
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList()),
                            ],
                          ),
                        );
                      }
                    },
                  ),

                  SizedBox(height: isMobile(context) ? 20 : 30),

                  // Payment Summary Section
                  Text(
                    'Payment Summary',
                    style: GoogleFonts.inter(
                      fontSize: isMobile(context) ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE53E3E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Responsive Payment Summary
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 500) {
                        // Mobile Layout - Card style
                        return Column(
                          children:
                              [
                                [
                                  'Full Amount',
                                  '₹${booking.fullAmount}',
                                  false,
                                ],
                                [
                                  'Advance Amount',
                                  '₹${booking.advanceAmount}',
                                  false,
                                ],
                                [
                                  'Pending Amount',
                                  '₹${booking.pendingAmount}',
                                  true,
                                ],
                              ].map((row) {
                                final isTotal = row[2] as bool;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isTotal
                                        ? (isDark
                                              ? Colors.green[900]
                                              : Colors.green[50])
                                        : (isDark
                                              ? Colors.grey[850]
                                              : Colors.grey[50]),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isTotal
                                          ? Colors.green.shade200
                                          : (isDark
                                                ? Colors.grey[700]!
                                                : Colors.grey[200]!),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        row[0] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: isTotal
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isTotal
                                              ? Colors.green[700]
                                              : (isDark
                                                    ? Colors.grey[300]
                                                    : Colors.grey[700]),
                                        ),
                                      ),
                                      Text(
                                        row[1] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: isTotal
                                              ? FontWeight.bold
                                              : FontWeight.w600,
                                          color: isTotal
                                              ? Colors.green[700]
                                              : (isDark
                                                    ? Colors.white
                                                    : Colors.black87),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                        );
                      } else {
                        // Tablet/Desktop Layout - Table style
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[600]!
                                  : Colors.grey[300]!,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Table(
                            columnWidths: const {
                              0: FlexColumnWidth(2),
                              1: FlexColumnWidth(2),
                            },
                            children: [
                              // Header Row
                              TableRow(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100],
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'Particulars',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'Amount',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                              // Payment Rows
                              ...([
                                [
                                  'Full Amount',
                                  '₹${booking.fullAmount}',
                                  false,
                                ],
                                [
                                  'Advance Amount',
                                  '₹${booking.advanceAmount}',
                                  false,
                                ],
                                [
                                  'Pending Amount',
                                  '₹${booking.pendingAmount}',
                                  true,
                                ],
                              ].asMap().entries.map((entry) {
                                final index = entry.key;
                                final row = entry.value;
                                final isTotal = row[2] as bool;
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color: isTotal
                                        ? (isDark
                                              ? Colors.green[900]
                                              : Colors.green[50])
                                        : (index % 2 == 0
                                              ? (isDark
                                                    ? Colors.grey[850]
                                                    : Colors.white)
                                              : (isDark
                                                    ? Colors.grey[800]
                                                    : Colors.grey[50])),
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        row[0] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: isTotal
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isTotal
                                              ? Colors.green[700]
                                              : (isDark
                                                    ? Colors.grey[300]
                                                    : Colors.grey[700]),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        row[1] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: isTotal
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isTotal
                                              ? Colors.green[700]
                                              : (isDark
                                                    ? Colors.white
                                                    : Colors.black87),
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList()),
                            ],
                          ),
                        );
                      }
                    },
                  ),

                  SizedBox(height: isMobile(context) ? 30 : 40),

                  // Responsive Signature Section
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 600) {
                        // Mobile Layout - Stack vertically
                        return Column(
                          children: [
                            Column(
                              children: [
                                Text(
                                  'Authorized Signature',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: isDark
                                      ? Colors.grey[600]
                                      : Colors.grey[400],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Container(
                              width: double.infinity,
                              height: 80,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isDark
                                      ? Colors.grey[600]!
                                      : Colors.grey[300]!,
                                  style: BorderStyle.solid,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'Signature',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[500],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      } else {
                        // Tablet/Desktop Layout - Side by side
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Authorized Signature',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 40),
                                Container(
                                  width: 200,
                                  height: 1,
                                  color: isDark
                                      ? Colors.grey[600]
                                      : Colors.grey[400],
                                ),
                              ],
                            ),
                            Container(
                              width: 150,
                              height: 80,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isDark
                                      ? Colors.grey[600]!
                                      : Colors.grey[300]!,
                                  style: BorderStyle.solid,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'Signature',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[500],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                    },
                  ),

                  SizedBox(height: isMobile(context) ? 20 : 30),

                  // Footer
                  Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: isMobile(context) ? 12 : 16,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Thank you for your business!',
                            style: GoogleFonts.inter(
                              fontSize: isMobile(context) ? 14 : 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFE53E3E),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Love of People | Trust of People',
                            style: GoogleFonts.inter(
                              fontSize: isMobile(context) ? 12 : 14,
                              fontStyle: FontStyle.italic,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
