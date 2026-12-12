import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/struk_model.dart';
import '../utils/format.dart';
import '../widgets/rp_icon.dart';
import '../widgets/rp_theme.dart';

class ReceiptModal extends StatefulWidget {
  final StrukModel struk;

  const ReceiptModal({
    super.key,
    required this.struk,
  });

  static Future<void> show(
    BuildContext context, {
    required StrukModel struk,
  }) {
    final c = RpColors.of(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Cetak Struk Transaksi',
      barrierColor: c.backdrop,
      transitionDuration: const Duration(milliseconds: 130),
      pageBuilder: (_, __, ___) => ReceiptModal(struk: struk),
      transitionBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: child,
      ),
    );
  }

  @override
  State<ReceiptModal> createState() => _ReceiptModalState();
}

class _ReceiptModalState extends State<ReceiptModal> {
  StatusState _status = const StatusState(
    kind: StatusKind.success,
    text: 'Struk digital telah diperbarui dan siap dicetak',
  );

  String get _resolvedWaktu => widget.struk.waktu.trim().isNotEmpty
      ? widget.struk.waktu
      : formatLocalDateTime(DateTime.now());

  Future<Uint8List> _buildPdfBytes() async {
    final s = widget.struk;
    final doc = pw.Document();
    final mono = pw.Font.courier();
    final monoBold = pw.Font.courierBold();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(12),
        build: (_) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'ROCK PIZZA RESTORAN',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: monoBold, fontSize: 13),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Jl. Letjen S. Parman No. 1, Jakarta Barat\nTelp: (021) 555-0199',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: mono, fontSize: 8.5),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(borderStyle: pw.BorderStyle.dashed, thickness: 0.8),
              pw.SizedBox(height: 4),
              _pdfMetaRow('No Transaksi:', s.idTransaksi, mono, monoBold),
              _pdfMetaRow('Waktu:', _resolvedWaktu, mono, monoBold),
              _pdfMetaRow('Pelanggan:', s.formattedPelanggan, mono, monoBold),
              pw.SizedBox(height: 4),
              pw.Divider(borderStyle: pw.BorderStyle.dashed, thickness: 0.8),
              pw.SizedBox(height: 4),
              if (s.daftarPesanan.isNotEmpty)
                ...s.daftarPesanan.map((item) {
                  final harga = item.isGratis ? 0 : item.hargaSatuan;
                  final sub = item.isGratis
                      ? 'GRATIS'
                      : 'Rp ${formatNumber(item.subtotal)}';
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          item.namaMenu,
                          style: pw.TextStyle(font: monoBold, fontSize: 9),
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              '  ${item.jumlah} x Rp${formatNumber(harga)}',
                              style: pw.TextStyle(font: mono, fontSize: 8.5),
                            ),
                            pw.Text(
                              sub,
                              style:
                                  pw.TextStyle(font: monoBold, fontSize: 8.5),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                })
              else
                pw.Text(
                  s.ringkasanPesanan,
                  style: pw.TextStyle(font: mono, fontSize: 8.5),
                ),
              pw.SizedBox(height: 4),
              pw.Divider(borderStyle: pw.BorderStyle.dashed, thickness: 0.8),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL BAYAR',
                    style: pw.TextStyle(font: monoBold, fontSize: 10.5),
                  ),
                  pw.Text(
                    formatRupiah(s.totalHarga),
                    style: pw.TextStyle(font: monoBold, fontSize: 10.5),
                  ),
                ],
              ),
              if (s.isMember) ...[
                pw.SizedBox(height: 3),
                pw.Text(
                  'Poin Didapat (Member): +${formatNumber(s.poinDidapat)} Poin',
                  style: pw.TextStyle(font: mono, fontSize: 8.5),
                ),
              ],
              pw.SizedBox(height: 10),
              pw.Text(
                'Terima Kasih Atas Kunjungan Anda!\nSimpan struk ini sebagai bukti pembayaran',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: mono, fontSize: 8),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  pw.Widget _pdfMetaRow(
    String label,
    String value,
    pw.Font mono,
    pw.Font monoBold,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: mono, fontSize: 8.5)),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(font: monoBold, fontSize: 8.5),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePrint() async {
    try {
      await Printing.layoutPdf(
        name: 'Struk-${widget.struk.idTransaksi}',
        onLayout: (_) => _buildPdfBytes(),
      );
      if (!mounted) return;
      setState(() {
        _status = const StatusState(
          kind: StatusKind.success,
          text: 'Struk berhasil dikirim ke antrean Printer!',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = const StatusState(
          kind: StatusKind.error,
          text: 'Gagal mencetak struk dari perangkat ini',
        );
      });
    }
  }

  Future<void> _handleSharePdf() async {
    try {
      final bytes = await _buildPdfBytes();
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Struk-${widget.struk.idTransaksi}.pdf',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = const StatusState(
          kind: StatusKind.error,
          text: 'Gagal membuka atau membagikan file struk',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final s = widget.struk;

    final iconBg = c.isDark ? const Color(0xFF401C18) : const Color(0xFFFDECEA);
    final iconBorder =
        c.isDark ? const Color(0xFF7A322A) : const Color(0xFFF5B7B1);
    final paperBg =
        c.isDark ? const Color(0xFF1B1512) : const Color(0xFFFFFFFF);
    final paperBorder =
        c.isDark ? const Color(0xFF4A3930) : const Color(0xFFDECDB8);
    final paperMuted =
        c.isDark ? const Color(0xFFBFA999) : const Color(0xFF5C4334);
    final dashColor =
        c.isDark ? const Color(0xFF6E5547) : const Color(0xFF8A6F5E);

    Widget dashedLine() => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '----------------------------------------',
            maxLines: 1,
            overflow: TextOverflow.clip,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: dashColor,
            ),
          ),
        );

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 455,
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            child: Material(
              color: c.dialog,
              elevation: 18,
              shadowColor: Colors.black45,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: c.dialogBorder, width: 1.5),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: iconBg,
                        border: Border.all(color: iconBorder, width: 1.5),
                      ),
                      child: const Center(
                        child: RpIcon(
                          'RECEIPT',
                          size: 24,
                          color: Color(0xFFD9321F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'CETAK STRUK TRANSAKSI',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 340),
                      decoration: BoxDecoration(
                        color: paperBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: paperBorder, width: 1),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: DefaultTextStyle(
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: c.ink,
                            fontSize: 11,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'ROCK PIZZA RESTORAN',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: c.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Jl. Letjen S. Parman No. 1, Jakarta Barat\nTelp: (021) 555-0199',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: paperMuted,
                                ),
                              ),
                              dashedLine(),
                              _metaRow('No Transaksi:', s.idTransaksi,
                                  paperMuted, c.ink),
                              const SizedBox(height: 4),
                              _metaRow(
                                  'Waktu:', _resolvedWaktu, paperMuted, c.ink),
                              const SizedBox(height: 4),
                              _metaRow(
                                'Pelanggan:',
                                s.formattedPelanggan,
                                paperMuted,
                                c.ink,
                              ),
                              dashedLine(),
                              if (s.daftarPesanan.isNotEmpty)
                                ...s.daftarPesanan.map((item) {
                                  final harga =
                                      item.isGratis ? 0 : item.hargaSatuan;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.namaMenu,
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: c.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '  ${item.jumlah} x Rp${formatNumber(harga)}',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 11,
                                                color: paperMuted,
                                              ),
                                            ),
                                            Text(
                                              item.isGratis
                                                  ? 'GRATIS'
                                                  : 'Rp ${formatNumber(item.subtotal)}',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: c.ink,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                })
                              else
                                Text(s.ringkasanPesanan),
                              dashedLine(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'TOTAL BAYAR',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: c.ink,
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(s.totalHarga),
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: c.greenText,
                                    ),
                                  ),
                                ],
                              ),
                              if (s.isMember) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Poin Didapat (Member): +${formatNumber(s.poinDidapat)} Poin',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: paperMuted,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              Text(
                                'Terima Kasih Atas Kunjungan Anda!\nSimpan struk ini sebagai bukti pembayaran',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: paperMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    StatusMessage(
                      status: _status,
                      center: true,
                      textAlign: TextAlign.center,
                      fontSize: 12,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: _handlePrint,
                        icon: const RpIcon(
                          'PRINTER',
                          size: 16,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Cetak',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: _handleSharePdf,
                        icon: const RpIcon(
                          'GLOBE',
                          size: 16,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Buka / Bagikan Struk',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: c.secBtnBg,
                          foregroundColor: c.secBtnText,
                          side: BorderSide(color: c.secBtnBorder, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaRow(String label, String value, Color muted, Color ink) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            color: muted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }
}
