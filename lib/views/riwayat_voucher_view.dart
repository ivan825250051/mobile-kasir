import 'package:flutter/material.dart';
import '../controllers/voucher_controller.dart';
import '../models/member_model.dart';
import '../models/voucher_model.dart';
import '../utils/format.dart';
import '../widgets/rp_theme.dart';
import 'barcode_modal.dart';

class RiwayatVoucherView extends StatefulWidget {
  final MemberModel member;
  final int refreshToken;
  final void Function(String title, String msg) onShowAlert;

  const RiwayatVoucherView({
    super.key,
    required this.member,
    this.refreshToken = 0,
    required this.onShowAlert,
  });

  @override
  State<RiwayatVoucherView> createState() => _RiwayatVoucherViewState();
}

class _RiwayatVoucherViewState extends State<RiwayatVoucherView> {
  final VoucherController _voucherController = VoucherController();
  final TextEditingController _searchController = TextEditingController();

  List<VoucherModel> _vouchers = [];
  String _search = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void didUpdateWidget(covariant RiwayatVoucherView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken ||
        oldWidget.member.idPelanggan != widget.member.idPelanggan) {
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
      final list = await _voucherController.getVouchersByMember(
        widget.member.idPelanggan,
      );
      if (!mounted) return;
      setState(() => _vouchers = list);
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

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final lower = _search.trim().toLowerCase();
    final filtered = _vouchers.where((v) {
      if (lower.isEmpty) return true;
      final key = '${v.kodeVoucher} ${v.menu.nama}'.toLowerCase();
      return key.contains(lower);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RIWAYAT PENUKARAN VOUCHER',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Daftar voucher yang telah Anda tukarkan',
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
                    hintText: 'Cari kode / menu hadiah...',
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
                'Belum ada riwayat penukaran voucher untuk akun Anda',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.mutedAlt),
              ),
            )
          else
            ...filtered.map((v) => _buildVoucherCard(c, v)),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(RpColors c, VoucherModel v) {
    final used = v.isUsed;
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
                      v.menu.nama.isNotEmpty ? v.menu.nama : '-',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatNumber(v.menu.harga)} Poin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.mutedAlt,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: used ? c.badgeRedBg : c.badgeGreenBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: used ? c.badgeRedBorder : c.badgeGreenBorder,
                    width: 1,
                  ),
                ),
                child: Text(
                  used ? 'Sudah Dipakai' : 'Belum Dipakai',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: used ? c.badgeRedText : c.badgeGreenText,
                  ),
                ),
              ),
            ],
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
                  'KODE VOUCHER',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: c.mutedAlt,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  v.kodeVoucher,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: c.readonlyText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: OutlinedButton(
              onPressed: () {
                BarcodeModal.show(
                  context,
                  kodeVoucher: v.kodeVoucher,
                  namaMenu: v.menu.nama,
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: c.orangeBtnBg,
                foregroundColor: c.orangeBtnText,
                side: BorderSide(color: c.orangeBtnBorder, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Lihat Barcode',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
