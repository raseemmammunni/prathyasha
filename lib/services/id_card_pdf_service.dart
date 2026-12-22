import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/squad.dart';

/// Builds and opens the print/save-PDF sheet for an official CR80 (85.6 × 54 mm)
/// Front & Back Prathyasha Kerala Volunteer Identity Card on A4 paper with
/// dashed cut guides so it can be printed at 100%, cut, and laminated.
abstract final class IdCardPdfService {
  static const PdfColor _navy = PdfColor.fromInt(0xFF0F2547);
  static const PdfColor _navySoft = PdfColor.fromInt(0xFFEDF2F8);
  static const PdfColor _navyBorder = PdfColor.fromInt(0xFFCBD6E5);
  static const PdfColor _green = PdfColor.fromInt(0xFF2E7D32);
  static const PdfColor _greenSoft = PdfColor.fromInt(0xFFEAF5EC);
  static const PdfColor _red = PdfColor.fromInt(0xFFD32F2F);
  static const PdfColor _redSoft = PdfColor.fromInt(0xFFFDECEC);
  static const PdfColor _textPrimary = PdfColor.fromInt(0xFF0F1B2D);
  static const PdfColor _textMuted = PdfColor.fromInt(0xFF5A687D);
  static const PdfColor _cutLine = PdfColor.fromInt(0xFF94A3B8);

  static const double cardWidthPt = 85.6 * PdfPageFormat.mm;
  static const double cardHeightPt = 54.0 * PdfPageFormat.mm;

  static String qrPayloadFor(VolunteerProfile profile) {
    return 'PRATHYASHA-KL|ID:${profile.memberId}|NAME:${profile.name}|'
        'SQUAD:${profile.squadName}|BG:${profile.bloodGroup}|'
        'VERIFIED:${profile.isVerified}|VALID:${profile.validThru}|'
        'LOC:${profile.baseLocation}';
  }

  static String _pdfSafe(String input) {
    return input
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('•', '|')
        .replaceAll('·', '|')
        .replaceAll('×', 'x');
  }

  static Future<Uint8List> buildPrintablePdf(VolunteerProfile profile) async {
    final doc = pw.Document(
      title: 'Prathyasha Volunteer ID - ${profile.memberId}',
      author: 'Prathyasha Kerala Civic Aid',
    );

    final pw.MemoryImage? photo =
        profile.photoBytes != null && profile.photoBytes!.isNotEmpty
            ? pw.MemoryImage(profile.photoBytes!)
            : null;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24 * PdfPageFormat.mm),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'PRATHYASHA | KERALA - PRINTABLE VOLUNTEER ID CARD',
                style: pw.TextStyle(
                  color: _navy,
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Standard CR80 Wallet Size (85.6 mm x 54 mm) | Print at 100% actual size | Cut along dashed lines & laminate',
                style: const pw.TextStyle(color: _textMuted, fontSize: 8.5),
              ),
              pw.SizedBox(height: 28),
              _label('FRONT SIDE'),
              pw.SizedBox(height: 6),
              _cutGuideWrapper(_buildFrontCard(profile, photo)),
              pw.SizedBox(height: 28),
              _label('BACK SIDE'),
              pw.SizedBox(height: 6),
              _cutGuideWrapper(_buildBackCard(profile)),
              pw.Spacer(),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: _navySoft,
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: _navyBorder, width: 0.6),
                ),
                child: pw.Text(
                  'Tip: Fold back-to-back or print on 250-300 GSM matte card stock before laminating. '
                  'The QR code can be scanned at hospital gates (e.g., Medical College Kozhikode) and relief checkpoints.',
                  style: const pw.TextStyle(color: _navy, fontSize: 8),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static Future<void> printOrSavePdf(VolunteerProfile profile) async {
    await Printing.layoutPdf(
      name: 'Prathyasha_ID_${profile.memberId}.pdf',
      onLayout: (_) => buildPrintablePdf(profile),
    );
  }

  static pw.Widget _label(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        color: _textMuted,
        fontSize: 7.5,
        fontWeight: pw.FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  static pw.Widget _cutGuideWrapper(pw.Widget card) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(5),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(
          color: _cutLine,
          width: 0.7,
          style: pw.BorderStyle.dashed,
        ),
      ),
      child: card,
    );
  }

  static pw.Widget _buildFrontCard(
    VolunteerProfile profile,
    pw.MemoryImage? photo,
  ) {
    return pw.Container(
      width: cardWidthPt,
      height: cardHeightPt,
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(3.2 * PdfPageFormat.mm),
        border: pw.Border.all(color: _navyBorder, width: 0.8),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 3.2 * PdfPageFormat.mm,
        verticalRadius: 3.2 * PdfPageFormat.mm,
        child: pw.Column(
          children: [
            // Authority Header Band
            pw.Container(
              height: 11.5 * PdfPageFormat.mm,
              color: _navy,
              padding: const pw.EdgeInsets.symmetric(horizontal: 10),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Text(
                        'PRATHYASHA | KERALA',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 0.9,
                        ),
                      ),
                      pw.Text(
                        'VOLUNTEER IDENTITY CARD',
                        style: const pw.TextStyle(
                          color: PdfColor.fromInt(0xFFCBD5E1),
                          fontSize: 5.2,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 5.5,
                      vertical: 2,
                    ),
                    decoration: pw.BoxDecoration(
                      color: profile.approvalStatus.name == 'approved'
                          ? _green
                          : profile.approvalStatus.name == 'rejected'
                              ? _red
                              : const PdfColor.fromInt(0xFFEF6C00),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(
                      profile.approvalStatus.pdfLabel,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 4.8,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(9, 7, 9, 5),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Portrait Photo Frame (passport aspect)
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 20.5 * PdfPageFormat.mm,
                          height: 25.0 * PdfPageFormat.mm,
                          decoration: pw.BoxDecoration(
                            color: _navySoft,
                            borderRadius: pw.BorderRadius.circular(4),
                            border: pw.Border.all(color: _navyBorder, width: 0.8),
                          ),
                          child: photo != null
                              ? pw.ClipRRect(
                                  horizontalRadius: 3.5,
                                  verticalRadius: 3.5,
                                  child: pw.Image(
                                    photo,
                                    fit: pw.BoxFit.cover,
                                  ),
                                )
                              : pw.Center(
                                  child: pw.Text(
                                    profile.initials,
                                    style: pw.TextStyle(
                                      color: _navy,
                                      fontSize: 16,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                        ),
                        pw.SizedBox(height: 3.5),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: pw.BoxDecoration(
                            color: _redSoft,
                            borderRadius: pw.BorderRadius.circular(3),
                            border: pw.Border.all(color: _red, width: 0.4),
                          ),
                          child: pw.Text(
                            'BLOOD: ${profile.bloodGroup}',
                            style: pw.TextStyle(
                              color: _red,
                              fontSize: 5.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(width: 9),

                    // Details + QR
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            profile.name.toUpperCase(),
                            maxLines: 1,
                            style: pw.TextStyle(
                              color: _navy,
                              fontSize: 9.2,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 1.5),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 4.5,
                              vertical: 1.5,
                            ),
                            decoration: pw.BoxDecoration(
                              color: _greenSoft,
                              borderRadius: pw.BorderRadius.circular(3),
                            ),
                            child: pw.Text(
                              profile.squadName.toUpperCase(),
                              style: pw.TextStyle(
                                color: _green,
                                fontSize: 5.2,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          _field('DESIGNATION', profile.role),
                          pw.SizedBox(height: 2.5),
                          _field('BASE / DISTRICT', profile.baseLocation),
                          pw.Spacer(),
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  _field('ID NO.', profile.memberId),
                                  pw.SizedBox(height: 2),
                                  _field('VALID THRU', profile.validThru),
                                ],
                              ),
                              pw.Container(
                                padding: const pw.EdgeInsets.all(2),
                                decoration: pw.BoxDecoration(
                                  color: PdfColors.white,
                                  border: pw.Border.all(
                                    color: _navyBorder,
                                    width: 0.5,
                                  ),
                                ),
                                child: pw.BarcodeWidget(
                                  barcode: pw.Barcode.qrCode(),
                                  data: qrPayloadFor(profile),
                                  width: 14.2 * PdfPageFormat.mm,
                                  height: 14.2 * PdfPageFormat.mm,
                                  color: _navy,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom official civic security stripe
            pw.SizedBox(
              height: 2.6 * PdfPageFormat.mm,
              child: pw.Row(
                children: [
                  pw.Expanded(flex: 3, child: pw.Container(color: _navy)),
                  pw.Expanded(flex: 1, child: pw.Container(color: _green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildBackCard(VolunteerProfile profile) {
    return pw.Container(
      width: cardWidthPt,
      height: cardHeightPt,
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(3.2 * PdfPageFormat.mm),
        border: pw.Border.all(color: _navyBorder, width: 0.8),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 3.2 * PdfPageFormat.mm,
        verticalRadius: 3.2 * PdfPageFormat.mm,
        child: pw.Column(
          children: [
            pw.Container(
              height: 7.5 * PdfPageFormat.mm,
              color: _navy,
              padding: const pw.EdgeInsets.symmetric(horizontal: 10),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'EMERGENCY VERIFICATION & TERMS',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 6.2,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  pw.Text(
                    profile.memberId,
                    style: const pw.TextStyle(
                      color: PdfColor.fromInt(0xFFCBD5E1),
                      fontSize: 6.0,
                    ),
                  ),
                ],
              ),
            ),
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(10, 6, 10, 5),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _field('AADHAAR NO.', profile.maskedAadhaar),
                        _field('EMERGENCY PHONE', profile.phone),
                        _field(
                          'BLOOD DONOR',
                          profile.availableToDonate
                              ? 'READY (${profile.bloodGroup})'
                              : 'PAUSED',
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    _field(
                      'RESIDENTIAL ADDRESS',
                      profile.address.isEmpty
                          ? profile.baseLocation
                          : profile.address,
                      maxLines: 2,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: _field(
                            'SKILLS',
                            profile.skills.isEmpty
                                ? 'General Relief Support'
                                : profile.skills.join(' | '),
                          ),
                        ),
                        pw.SizedBox(width: 6),
                        _field(
                          'VERIFIED BY',
                          profile.isIndependent
                              ? 'Self (Individual)'
                              : (profile.verifiedByAuthority ??
                                  'Pending Org Consent'),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4.5),
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.all(4),
                      decoration: pw.BoxDecoration(
                        color: _navySoft,
                        borderRadius: pw.BorderRadius.circular(3),
                      ),
                      child: pw.Text(
                        '112 ERSS  |  108 Ambulance  |  1070 KSDMA  |  1077 District EOC',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          color: _navy,
                          fontSize: 5.2,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Spacer(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _sigLine('HOLDER SIGNATURE'),
                        _sigLine('AUTHORIZED SIGNATORY'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            pw.SizedBox(
              height: 2.6 * PdfPageFormat.mm,
              child: pw.Row(
                children: [
                  pw.Expanded(flex: 3, child: pw.Container(color: _navy)),
                  pw.Expanded(flex: 1, child: pw.Container(color: _green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _field(String label, String value, {int maxLines = 1}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            color: _textMuted,
            fontSize: 4.3,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
        pw.Text(
          _pdfSafe(value),
          maxLines: maxLines,
          style: pw.TextStyle(
            color: _textPrimary,
            fontSize: 5.9,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static pw.Widget _sigLine(String label) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Container(
          width: 28 * PdfPageFormat.mm,
          height: 0.5,
          color: _navyBorder,
        ),
        pw.SizedBox(height: 1.5),
        pw.Text(
          label,
          style: const pw.TextStyle(
            color: _textMuted,
            fontSize: 4.3,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
