import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../features/customer/domain/customer_model.dart';

class CustomerHistory {
  static const PdfColor burgundy = PdfColor.fromInt(0xFF800020);
  static const PdfColor gold = PdfColor.fromInt(0xFFD4AF37);
  static const PdfColor lightBurgundy = PdfColor.fromInt(0xFFFFF0F0);

  static Future<void> printCustomerStatement(CustomerStatementDTO statement) async {
    final pdf = pw.Document();

    final fontData = await PdfGoogleFonts.almaraiRegular();
    final boldFontData = await PdfGoogleFonts.almaraiBold();

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: fontData,
          bold: boldFontData,
        ),
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(),
          pw.SizedBox(height: 20),
          _buildCustomerSummary(statement),
          pw.SizedBox(height: 24),
          _buildTransactionsTable(statement.transactions),
          pw.SizedBox(height: 30),
          _buildBalanceFooter(statement.currentBalance),
        ],
        footer: (context) => _buildFooter(context),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: _safeFileName("${statement.customerName} كشف حساب "),
    );
  }

  static pw.Widget _buildHeader() {
    return pw.Column(
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: pw.BoxDecoration(
            color: burgundy,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Text(
            'كشف حساب',
            style: const pw.TextStyle(color: PdfColors.white, fontSize: 18),
          ),
        ),
        pw.Divider(color: gold, thickness: 2),
      ],
    );
  }

  static pw.Widget _buildCustomerSummary(CustomerStatementDTO statement) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: lightBurgundy,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: gold, width: 0.5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('اسم العميل: ${statement.customerName}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)
          ),
          pw.Text(
              'تاريخ التقرير: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTransactionsTable(List<TransactionDTO> transactions) {
    const headers = ['المبلغ', 'التفاصيل', 'العملية', 'التاريخ', 'الرقم'];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: List<List<dynamic>>.generate(
        transactions.length,
            (index) {
          final t = transactions[index];
          return [
            '${t.amount.toStringAsFixed(2)} د.أ',
            t.items.join('\n'),
            _translateType(t.type),
            DateFormat('yyyy/MM/dd').format(t.dateTime),
            '#${t.referenceId}',
          ];
        },
      ),
      headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: burgundy),
      cellHeight: 35,
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignment: pw.Alignment.center,
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      oddRowDecoration: const pw.BoxDecoration(color: lightBurgundy),
    );
  }

  static pw.Widget _buildBalanceFooter(double balance) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      children: [
        pw.Container(
          width: 220,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: burgundy,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'الرصيد المتبقي',
                style: pw.TextStyle(color: gold, fontWeight: pw.FontWeight.bold, fontSize: 13),
              ),
              pw.Text(
                '${balance.toStringAsFixed(3)} د.أ',
                style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(color: gold, thickness: 1),
        pw.Text('صفحة ${context.pageNumber} من ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8)
        ),
      ],
    );
  }

  static String _translateType(String type) {
    switch (type.toUpperCase()) {
      case 'SALE':
        return 'فاتورة بيع';
      case 'PAYMENT':
        return 'دفعة نقدية';
      case 'RETURN':
        return 'مرتجع';
      default:
        return type;
    }
  }

  static String _safeFileName(String title) {
    final now = DateTime.now();
    return '${title}_${now.year}-${now.month}-${now.day}.pdf';
  }
}