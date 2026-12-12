import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import '../utils/code39.dart';
import '../widgets/rp_icon.dart';
import '../widgets/rp_theme.dart';

class BarcodeModal extends StatefulWidget {
  final String kodeVoucher;
  final String namaMenu;

  const BarcodeModal({
    super.key,
    required this.kodeVoucher,
    required this.namaMenu,
  });

  static Future<void> show(
    BuildContext context, {
    required String kodeVoucher,
    required String namaMenu,
  }) {
    final c = RpColors.of(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Barcode Voucher',
      barrierColor: c.backdrop,
      transitionDuration: const Duration(milliseconds: 130),
      pageBuilder: (_, __, ___) => BarcodeModal(
        kodeVoucher: kodeVoucher,
        namaMenu: namaMenu,
      ),
      transitionBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: child,
      ),
    );
  }

  @override
  State<BarcodeModal> createState() => _BarcodeModalState();
}

class _BarcodeModalState extends State<BarcodeModal> {
  StatusState? _feedback;
  bool _saving = false;

  String get _cleanCode => widget.kodeVoucher.toUpperCase();
  String get _menuName =>
      widget.namaMenu.trim().isNotEmpty ? widget.namaMenu.trim() : '-';

  Future<void> _handleCopy() async {
    try {
      await Clipboard.setData(ClipboardData(text: _cleanCode));
      if (!mounted) return;
      setState(() {
        _feedback = const StatusState(
          kind: StatusKind.success,
          text: 'Kode voucher berhasil disalin ke clipboard!',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _feedback = const StatusState(
          kind: StatusKind.info,
          text: 'Salin kode secara manual dari kolom di atas',
        );
      });
    }
  }

  Future<void> _handleSavePng() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          throw Exception('Izin penyimpanan/galeri ditolak');
        }
      }

      final bytes = await renderCode39PngBytes(_cleanCode, _menuName);
      if (bytes == null) {
        throw Exception('Gagal merender gambar barcode');
      }

      final fileName = 'Barcode-$_cleanCode.png';
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      await Gal.putImage(file.path);

      if (!mounted) return;
      setState(() {
        _feedback = StatusState(
          kind: StatusKind.success,
          text: 'Barcode berhasil disimpan ke: $fileName',
        );
      });
    } catch (err) {
      if (!mounted) return;
      final msg = err.toString().replaceFirst('Exception: ', '');
      setState(() {
        _feedback = StatusState(
          kind: StatusKind.error,
          text: 'Gagal menyimpan barcode: $msg',
        );
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final metrics = Code39Metrics.compute(_cleanCode);
    final aspectRatio = metrics.canvasWidth / metrics.canvasHeight;

    final iconBg = c.isDark ? const Color(0xFF401C18) : const Color(0xFFFDECEA);
    final iconBorder =
        c.isDark ? const Color(0xFF7A322A) : const Color(0xFFF5B7B1);
    final codeBoxBg =
        c.isDark ? const Color(0xFF2E231D) : const Color(0xFFF5ECE1);
    final codeBoxText =
        c.isDark ? const Color(0xFFF7C644) : const Color(0xFF2C1810);
    final copyBtnBg =
        c.isDark ? const Color(0xFF45281C) : const Color(0xFF4A1D0E);
    final copyBtnFg =
        c.isDark ? const Color(0xFFFAF3EA) : const Color(0xFFFFFFFF);

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 460,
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
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: iconBg,
                        border: Border.all(color: iconBorder, width: 1.5),
                      ),
                      child: const Center(
                        child: RpIcon(
                          'BARCODE',
                          size: 24,
                          color: Color(0xFFD9321F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'BARCODE VOUCHER MENU',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tunjukkan barcode atau kode voucher di bawah ini kepada Kasir:',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: c.isDark
                            ? const Color(0xFFC9B4A4)
                            : const Color(0xFF755B4C),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: c.isDark
                              ? const Color(0xFF4A3930)
                              : const Color(0xFFDFCEB8),
                          width: 1,
                        ),
                      ),
                      child: AspectRatio(
                        aspectRatio: aspectRatio,
                        child: CustomPaint(
                          painter: Code39BarcodePainter(
                            rawCode: _cleanCode,
                            menuName: _menuName,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: codeBoxBg,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: c.inputBorder, width: 1),
                            ),
                            child: SelectableText(
                              _cleanCode,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: codeBoxText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            onPressed: _handleCopy,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: copyBtnBg,
                              foregroundColor: copyBtnFg,
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Salin Kode',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_feedback != null) ...[
                      const SizedBox(height: 12),
                      StatusMessage(
                        status: _feedback,
                        center: true,
                        textAlign: TextAlign.center,
                        fontSize: 12,
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _handleSavePng,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _saving
                              ? 'Menyimpan...'
                              : 'Simpan Barcode ke Device (.PNG)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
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
}
