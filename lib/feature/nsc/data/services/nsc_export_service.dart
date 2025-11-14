import 'dart:io';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/nsc_model.dart';
import '../../domain/models/nsc_summary_model.dart';

class NSCExportService {
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  final NumberFormat _currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);

  /// Export NSC portfolio to PDF
  Future<String> exportToPDF({
    required List<NSCModel> nscs,
    required NSCSummaryModel summary,
    String? fileName,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Header
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'NSC Portfolio Summary',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Generated on ${_dateFormatter.format(now)}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.blue100,
                      shape: pw.BoxShape.circle,
                    ),
                    child: pw.Text(
                      'NSC',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary Section
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Portfolio Overview',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryItem('Total NSCs', summary.totalNSCs.toString()),
                      _buildSummaryItem(
                        'Active NSCs',
                        summary.activeNSCs.toString(),
                      ),
                      _buildSummaryItem(
                        'Matured NSCs',
                        summary.maturedNSCs.toString(),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryItem(
                        'Total Investment',
                        _currencyFormatter.format(summary.totalActiveAmount),
                      ),
                      _buildSummaryItem(
                        'Expected Returns',
                        _currencyFormatter.format(summary.expectedReturns),
                      ),
                      _buildSummaryItem(
                        'Avg Interest Rate',
                        '${summary.averageInterestRate.toStringAsFixed(2)}%',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // NSC Details Table
            pw.Text(
              'Certificate Details',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              children: [
                // Header row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Certificate #', isHeader: true),
                    _buildTableCell('Post Office', isHeader: true),
                    _buildTableCell('Principal', isHeader: true),
                    _buildTableCell('Rate', isHeader: true),
                    _buildTableCell('Maturity', isHeader: true),
                    _buildTableCell('Status', isHeader: true),
                  ],
                ),
                // Data rows
                ...nscs.map((nsc) {
                  return pw.TableRow(
                    children: [
                      _buildTableCell(nsc.certificateNumber),
                      _buildTableCell(nsc.postOfficeName, maxWidth: 80),
                      _buildTableCell(_currencyFormatter.format(nsc.principalAmount)),
                      _buildTableCell('${nsc.interestRate}%'),
                      _buildTableCell(_dateFormatter.format(nsc.maturityDate)),
                      _buildTableCell(nsc.status.toUpperCase()),
                    ],
                  );
                }).toList(),
              ],
            ),
          ];
        },
      ),
    );

    // Save PDF
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${fileName ?? 'nsc_portfolio_${now.millisecondsSinceEpoch}.pdf'}');
    await file.writeAsBytes(await pdf.save());

    return file.path;
  }

  pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false, double? maxWidth}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Container(
        constraints: maxWidth != null ? pw.BoxConstraints(maxWidth: maxWidth) : null,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: isHeader ? 10 : 9,
            fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
          maxLines: 2,
          overflow: pw.TextOverflow.clip,
        ),
      ),
    );
  }

  /// Export NSC portfolio to CSV
  Future<String> exportToCSV({
    required List<NSCModel> nscs,
    required NSCSummaryModel summary,
    String? fileName,
  }) async {
    final now = DateTime.now();
    final csvData = <List<dynamic>>[];

    // Header row
    csvData.add([
      'Certificate Number',
      'Investment Name',
      'Post Office',
      'Principal Amount',
      'Interest Rate (%)',
      'Tenure (Years)',
      'Purchase Date',
      'Maturity Date',
      'Maturity Amount',
      'Interest Earned',
      'Status',
      'Days to Maturity',
    ]);

    // Data rows
    for (final nsc in nscs) {
      csvData.add([
        nsc.certificateNumber,
        nsc.investmentName,
        nsc.postOfficeName,
        nsc.principalAmount,
        nsc.interestRate,
        nsc.tenureYears,
        _dateFormatter.format(nsc.purchaseDate),
        _dateFormatter.format(nsc.maturityDate),
        nsc.maturityAmount,
        nsc.maturityAmount - nsc.principalAmount,
        nsc.status,
        nsc.getDaysToMaturity(),
      ]);
    }

    // Summary row
    csvData.add([]);
    csvData.add(['Summary']);
    csvData.add(['Total NSCs', summary.totalNSCs]);
    csvData.add(['Active NSCs', summary.activeNSCs]);
    csvData.add(['Matured NSCs', summary.maturedNSCs]);
    csvData.add(['Total Investment', summary.totalActiveAmount]);
    csvData.add(['Expected Returns', summary.expectedReturns]);
    csvData.add(['Average Interest Rate', '${summary.averageInterestRate.toStringAsFixed(2)}%']);

    final csvString = const ListToCsvConverter().convert(csvData);

    // Save CSV
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${fileName ?? 'nsc_portfolio_${now.millisecondsSinceEpoch}.csv'}');
    await file.writeAsString(csvString);

    return file.path;
  }

  /// Share exported file
  Future<void> shareFile(String filePath, {String? subject}) async {
    final file = XFile(filePath);
    await Share.shareXFiles(
      [file],
      subject: subject ?? 'NSC Portfolio Export',
    );
  }
}

