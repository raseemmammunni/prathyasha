import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/organization.dart';

/// Builds a formal A4 Landscape printable Appreciation Certificate PDF for a
/// Prathyasha Kerala volunteer issued by their Organization authority.
abstract final class CertificatePdfService {
  static const PdfColor _navy = PdfColor.fromInt(0xFF0F2547);
  static const PdfColor _gold = PdfColor.fromInt(0xFFB45309);
  static const PdfColor _green = PdfColor.fromInt(0xFF2E7D32);
  static const PdfColor _softBg = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor _textMuted = PdfColor.fromInt(0xFF5A687D);
  static const PdfColor _border = PdfColor.fromInt(0xFFCBD6E5);

  static String _pdfSafe(String input) {
    return input
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('•', '|')
        .replaceAll('·', '|')
        .replaceAll('×', 'x');
  }

  static Future<Uint8List> buildCertificatePdf(
    AppreciationCertificate cert,
  ) async {
    final doc = pw.Document(
      title: 'Prathyasha Certificate - ${cert.volunteerName}',
      author: cert.organizationName,
    );

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(14 * PdfPageFormat.mm),
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              border: pw.Border.all(color: _navy, width: 3),
            ),
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 34, vertical: 24),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _gold, width: 1.2),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'PRATHYASHA | KERALA CIVIC AID',
                        style: pw.TextStyle(
                          color: _navy,
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      pw.Text(
                        'CERT ID: ${_pdfSafe(cert.id)}',
                        style: const pw.TextStyle(
                          color: _textMuted,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 18),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _softBg,
                      borderRadius: pw.BorderRadius.circular(14),
                      border: pw.Border.all(color: _border, width: 0.7),
                    ),
                    child: pw.Text(
                      _pdfSafe(cert.organizationName.toUpperCase()),
                      style: pw.TextStyle(
                        color: _green,
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 16),
                  pw.Text(
                    'CERTIFICATE OF APPRECIATION',
                    style: pw.TextStyle(
                      color: _navy,
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.6,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Container(width: 90, height: 2, color: _gold),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'This certificate is proudly presented to',
                    style: const pw.TextStyle(color: _textMuted, fontSize: 11.5),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    _pdfSafe(cert.volunteerName.toUpperCase()),
                    style: pw.TextStyle(
                      color: _navy,
                      fontSize: 28,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Volunteer ID: ${_pdfSafe(cert.volunteerId)}',
                    style: const pw.TextStyle(color: _textMuted, fontSize: 9.5),
                  ),
                  pw.SizedBox(height: 16),
                  pw.ConstrainedBox(
                    constraints: const pw.BoxConstraints(maxWidth: 520),
                    child: pw.Text(
                      _pdfSafe(cert.citation),
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(
                        color: _navy,
                        fontSize: 12,
                        lineSpacing: 1.45,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 18),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _softBg,
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border.all(color: _border, width: 0.6),
                    ),
                    child: pw.Row(
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        _stat('MISSIONS COMPLETED', '${cert.missionsCount}'),
                        pw.SizedBox(width: 28),
                        _stat('MEALS SERVED', '${cert.mealsServed}'),
                        pw.SizedBox(width: 28),
                        _stat('BLOOD UNITS', '${cert.bloodUnits}'),
                      ],
                    ),
                  ),
                  pw.Spacer(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _sigBlock(
                        label: 'ISSUED ON',
                        title: _pdfSafe(cert.issuedDate),
                        subtitle: 'Verified Civic Service Record',
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: _green, width: 1.2),
                          borderRadius: pw.BorderRadius.circular(20),
                        ),
                        child: pw.Text(
                          'OFFICIAL SEAL',
                          style: pw.TextStyle(
                            color: _green,
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      _sigBlock(
                        label: _pdfSafe(cert.authorityTitle.toUpperCase()),
                        title: _pdfSafe(cert.authorityName),
                        subtitle: _pdfSafe(cert.organizationName),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    return doc.save();
  }

  static Future<void> printOrSaveCertificate(
    AppreciationCertificate cert,
  ) async {
    await Printing.layoutPdf(
      name: 'Prathyasha_Certificate_${cert.volunteerId}.pdf',
      onLayout: (_) => buildCertificatePdf(cert),
    );
  }

  static pw.Widget _stat(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
            color: _navy,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          style: pw.TextStyle(
            color: _textMuted,
            fontSize: 7,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  static pw.Widget _sigBlock({
    required String label,
    required String title,
    required String subtitle,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Container(width: 140, height: 0.7, color: _navy),
        pw.SizedBox(height: 4),
        pw.Text(
          title,
          style: pw.TextStyle(
            color: _navy,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          '$label | $subtitle',
          style: const pw.TextStyle(color: _textMuted, fontSize: 7.5),
        ),
      ],
    );
  }
}
