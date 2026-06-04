import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' as intl;

import '../features/sales/domain/sales_models.dart';


class SaleInvoice {
  static const PdfColor burgundy = PdfColor.fromInt(0xFF800020);
  static const PdfColor gold = PdfColor.fromInt(0xFFD4AF37);
  static const PdfColor light = PdfColor.fromInt(0xFFF4E6E9);

  static Future<void> printSaleInvoice(SaleResponse sale) async {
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
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildCustomerInfo(sale),
          pw.SizedBox(height: 20),
          _buildInvoiceTable(sale),
          pw.SizedBox(height: 20),
          _buildSummary(sale),
          pw.SizedBox(height: 20),
          pw.Divider(color: light),
          pw.SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: _safeFileName("${sale.id}فاتورة رقم : "),
    );
  }

  static pw.Widget _buildHeader(SaleResponse sale) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "كيستون - Keystone",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: burgundy,
              ),
            ),
            pw.Text("لأجمل بطاقات الأفراح"),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text("رقم الفاتورة: #${sale.id}",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(
                "التاريخ: ${intl.DateFormat('yyyy/MM/dd').format(sale.date)}"),
            if (sale.facebook)
              pw.Container(
                padding: const pw.EdgeInsets.all(4),
                decoration: const pw.BoxDecoration(color: burgundy),
                child: pw.Text("طلب فيسبوك",
                    style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
              ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerInfo(SaleResponse sale) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        children: [
          _buildInfoRow("العميل:", sale.customerName ?? "غير مسجل"),
          _buildInfoRow("رقم الهاتف:", sale.customerPhone ?? "---"),
          if (sale.deliveryTarget != null && sale.deliveryTarget!.isNotEmpty)
            _buildInfoRow("جهة التوصيل:", sale.deliveryTarget!),
        ],
      ),
    );
  }

  static pw.Widget _buildInvoiceTable(SaleResponse sale) {
    final headers = ['السعر', 'الكمية', 'اسم العريس', 'المنتج'];

    return pw.TableHelper.fromTextArray(
      oddRowDecoration: const pw.BoxDecoration(
        color: light,
      ),

      headers: headers,
      data: sale.items.map((item) {
        return [
          item.price.toStringAsFixed(2),
          item.quantity.toString(),
          item.groomName ?? "---",
          item.productName,
        ];
      }).toList(),
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: burgundy),
      cellHeight: 30,
      cellAlignment: pw.Alignment.center,
    );
  }

  static pw.Widget _buildSummary(SaleResponse sale) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 1,
          child: pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: burgundy, width: 0.5),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: const pw.BoxDecoration(
                    color: burgundy,
                    borderRadius: pw.BorderRadius.vertical(top: pw.Radius.circular(7)),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      "التفاصيل المالية",
                      style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),

                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: pw.Column(
                    children: [
                      _buildSummaryRow("إجمالي المنتجات:", (sale.totalAmount + sale.discount
                          - sale.deliveryFee - sale.designFee)),
                      if (sale.designFee > 0) _buildSummaryRow("أجور تصميم:", sale.designFee),
                      if (sale.deliveryFee > 0) _buildSummaryRow("أجور توصيل:", sale.deliveryFee),
                      if (sale.discount > 0) _buildSummaryRow("الخصم الممنوح:", -sale.discount, isDiscount: true),

                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 4),
                        child: pw.Divider(color: PdfColors.grey300, thickness: 0.5),
                      ),

                      _buildSummaryRow("الإجمالي الصافي:", sale.totalAmount, isBold: true),
                      _buildSummaryRow("المبلغ الواصل (المقدم):", sale.deposit, color: PdfColors.green700),
                    ],
                  ),
                ),

                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: const pw.BoxDecoration(
                    color: light,
                    borderRadius: pw.BorderRadius.vertical(bottom: pw.Radius.circular(7)),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "المبلغ المتبقي للتحصيل:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: burgundy, fontSize: 11),
                      ),
                      pw.Text(
                        "${sale.remainingAmount.toStringAsFixed(2)} JOD",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: burgundy, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        pw.Expanded(flex: 1, child: pw.SizedBox()),

      ],
    );
  }

  static pw.Widget _buildSummaryRow(String label, double value,
      {bool isBold = false, bool isDiscount = false, PdfColor? color})
  {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : null,
              color: isBold ? PdfColors.black : PdfColors.grey700,
            ),
          ),
          pw.Text(
            "${value.toStringAsFixed(2)} JOD",
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : null,
              color: color ?? (isDiscount ? PdfColors.red : PdfColors.black),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 80, child: pw.Text(
              label,
              style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold
              )
          )),
          pw.Text(value),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Center(
      child: pw.Text("شكراً لاختياركم لنا - نسعد بخدمتكم دائماً",
          style: const pw.TextStyle(fontSize: 10)),
    );
  }

  static String _safeFileName(String title) {
    final now = DateTime.now();
    return '${title}_${now.year}-${now.month}-${now.day}.pdf';
  }

}