import 'package:flutter/material.dart';
import '../controllers/struk_controller.dart';
import '../models/member_model.dart';
import '../models/struk_model.dart';
import '../utils/format.dart';
import '../widgets/rp_icon.dart';
import '../widgets/rp_theme.dart';
import 'receipt_modal.dart';

class RiwayatPesananView extends StatefulWidget {
  final MemberModel member;
  final void Function(String title, String msg) onShowAlert;

  const RiwayatPesananView({
    super.key,
    required this.member,
    required this.onShowAlert,
  });

  @override
  State<RiwayatPesananView> createState() => _RiwayatPesananViewState();
}

class _RiwayatPesananViewState extends State<RiwayatPesananView> {
  final StrukController _strukController = StrukController();
  final TextEditingController _searchController = TextEditingController();

  List<StrukModel> _strukList = [];
  String _search = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void didUpdateWidget(covariant RiwayatPesananView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.member.idPelanggan != widget.member.idPelanggan) {
      _refreshData();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    if (mounted) setState(() => _loading = true);
    try {
      final list = await _strukController.getStrukByMember(
        widget.member.idPelanggan,
      );
      if (!mounted) return;
      setState(() => _strukList = list);
    } catch (err) {
      if (!mounted) return;
      widget.onShowAlert(
        'Database Error',
        err.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatBullets(String raw) {
    if (raw.isEmpty || raw == '-') return '-';
    final formatted = raw.replaceAll(', ', '\n• ');
    return formatted.startsWith('• ') ? formatted : '• $formatted';
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final lower = _search.trim().toLowerCase();
    final filtered = _strukList.where((s) {
      if (lower.isEmpty) return true;
      final key =
          '${s.idTransaksi} ${s.waktu} ${s.formattedPelanggan} ${s.ringkasanPesanan}'
              .toLowerCase();
      return key.contains(lower);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RIWAYAT PESANAN SAYA',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Daftar seluruh riwayat pesanan Anda sebagai member',
            style: TextStyle(fontSize: 12, color: c.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _search = val),
                  style: TextStyle(fontSize: 14, color: c.ink),
                  decoration: c.inputDecoration(
                    hintText: 'Cari ID transaksi / menu / meja...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: OutlinedButton(
                  onPressed: _loading ? null : _refreshData,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.secBtnBg,
                    foregroundColor: c.secBtnText,
                    side: BorderSide(color: c.secBtnBorder, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _loading ? '...' : 'Refresh',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.rowCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: c.isDark
                      ? const Color(0xFF3A2C25)
                      : const Color(0xFFE3D4C1),
                  width: 1,
                ),
              ),
              child: Text(
                'Belum ada riwayat pesanan untuk akun member Anda',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.mutedAlt),
              ),
            )
          else
            ...filtered.map((s) => _buildOrderCard(c, s)),
        ],
      ),
    );
  }

  Widget _buildOrderCard(RpColors c, StrukModel s) {
    final bullets = _formatBullets(s.ringkasanPesanan);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: c.mobileCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.idTransaksi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.waktu,
                      style: TextStyle(fontSize: 11.5, color: c.mutedAlt),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: s.sudahDiambil ? c.badgeGreenBg : c.badgeRedBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color:
                        s.sudahDiambil ? c.badgeGreenBorder : c.badgeRedBorder,
                    width: 1,
                  ),
                ),
                child: Text(
                  s.sudahDiambil ? 'Sudah Diambil' : 'Belum Diambil',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: s.sudahDiambil ? c.badgeGreenText : c.badgeRedText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: c.dividerSoft, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PELANGGAN & MEJA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                          color: c.mutedAlt,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.formattedPelanggan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'TOTAL BAYAR',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                        color: c.mutedAlt,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(s.totalHarga),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: c.badgeGreenText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: c.subBoxBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.subBoxBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RINCIAN PESANAN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: c.mutedAlt,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bullets,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: c.readonlyText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: () => ReceiptModal.show(context, struk: s),
              icon: RpIcon('PRINTER', size: 14, color: c.orangeBtnText),
              label: const Text(
                'Lihat & Cetak',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: c.orangeBtnBg,
                foregroundColor: c.orangeBtnText,
                side: BorderSide(color: c.orangeBtnBorder, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
