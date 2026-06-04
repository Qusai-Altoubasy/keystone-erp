import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../features/purchase/domain/purchase_models.dart';

class PurchaseInvoice {
  static const PdfColor burgundy = PdfColor.fromInt(0xFF800020);
  static const PdfColor gold = PdfColor.fromInt(0xFFD4AF37);
  static const PdfColor lightBurgundy = PdfColor.fromInt(0xFFFFF0F0);

  static Future<void> printPurchaseInvoice(PurchaseDetailResponse purchase) async {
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
        build: (context) => [
          _buildHeader(purchase),
          pw.SizedBox(height: 20),
          _buildInfoTable(purchase),
          pw.SizedBox(height: 20),
          _buildItemsTable(purchase),
        ],
        footer: (context) => _buildFooter(context),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: _safeFileName("${purchase.id}فاتورة رقم : "),
    );
  }

  static pw.Widget _buildHeader(PurchaseDetailResponse purchase) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'كيستون',
                  style: pw.TextStyle(
                    fontSize: 24,
                    color: burgundy,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Keystone',
                  style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
                ),
              ],
            ),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: pw.BoxDecoration(
                color: burgundy,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                'فاتورة مشتريات',
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 18),
              ),
            ),
          ],
        ),
        pw.Divider(color: gold, thickness: 2),
      ],
    );
  }

  static pw.Widget _buildInfoTable(PurchaseDetailResponse purchase) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: lightBurgundy,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: gold, width: 0.5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _infoItem('تاريخ الفاتورة', DateFormat('yyyy/MM/dd').format(purchase.date)),
          _infoItem('عدد الأصناف', purchase.items.length.toString()),
          _infoItem('التكلفة الإجمالية', purchase.totalCost.toString()),
          _infoItem('رقم الفاتورة', '#${purchase.id}'),
        ],
      ),
    );
  }

  static pw.Widget _infoItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.SizedBox(height: 4),
        pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: burgundy)),
      ],
    );
  }

  static pw.Widget _buildItemsTable(PurchaseDetailResponse purchase) {
    const headers = ['التكلفة', 'الكمية', 'الصنف', '#'];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: List<List<dynamic>>.generate(
        purchase.items.length,
            (index) {
          final item = purchase.items[index];
          return [
            '${item.cost.toStringAsFixed(2)} د.أ',
            item.quantity,
            item.productName,
            index + 1,
          ];
        },
      ),
      headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: burgundy),
      cellHeight: 30,
      cellAlignment: pw.Alignment.center,
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      oddRowDecoration: const pw.BoxDecoration(color: lightBurgundy),
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(color: gold, thickness: 1),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('نظام إدارة كيستون - Keystone ERP', style: const pw.TextStyle(fontSize: 8)),
            pw.Text('صفحة ${context.pageNumber} من ${context.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
          ],
        ),
      ],
    );
  }

  static String _safeFileName(String title) {
    final now = DateTime.now();
    return '${title}_${now.year}-${now.month}-${now.day}.pdf';
  }

}