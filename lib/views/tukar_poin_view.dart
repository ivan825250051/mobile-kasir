import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/menu_controller.dart';
import '../controllers/voucher_controller.dart';
import '../models/member_model.dart';
import '../models/menu_model.dart';
import '../utils/format.dart';
import '../widgets/combo_select.dart';
import '../widgets/rp_theme.dart';
import 'barcode_modal.dart';

class TukarPoinView extends StatefulWidget {
  final MemberModel member;
  final ValueChanged<MemberModel> onMemberUpdated;
  final VoidCallback? onVoucherCreated;
  final void Function(String title, String msg) onShowAlert;

  const TukarPoinView({
    super.key,
    required this.member,
    required this.onMemberUpdated,
    this.onVoucherCreated,
    required this.onShowAlert,
  });

  @override
  State<TukarPoinView> createState() => _TukarPoinViewState();
}

class _TukarPoinViewState extends State<TukarPoinView> {
  final RpMenuController _menuController = RpMenuController();
  final AuthController _authController = AuthController();
  final VoucherController _voucherController = VoucherController();

  List<MenuModel> _availableMenus = [];
  String _selectedMenuId = '';
  bool _loading = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    if (mounted) setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _menuController.getAllMenu(),
        _authController.cariMember(widget.member.idPelanggan),
      ]);
      if (!mounted) return;
      final menus = results[0] as List<MenuModel>;
      final updatedMember = results[1] as MemberModel?;

      setState(() {
        _availableMenus = menus.where((m) => m.statusTersedia).toList();
      });
      if (updatedMember != null) {
        widget.onMemberUpdated(updatedMember);
      }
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

  MenuModel? get _selectedMenu {
    for (final m in _availableMenus) {
      if (m.id == _selectedMenuId) return m;
    }
    return null;
  }

  Future<void> _handleTukarPoin() async {
    final selected = _selectedMenu;
    if (selected == null) {
      widget.onShowAlert(
        'Peringatan',
        'Silakan pilih menu yang ingin ditukar terlebih dahulu!',
      );
      return;
    }

    final poinDimiliki = widget.member.poin;
    final poinButuh = selected.harga;
    if (poinDimiliki < poinButuh) {
      widget.onShowAlert(
        'Poin Tidak Cukup',
        'Poin aktif Anda (${formatNumber(poinDimiliki)} Poin) belum mencukupi '
            'untuk menukar ${selected.nama} (${formatNumber(poinButuh)} Poin)',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await _voucherController.tukarPoinKeVoucher(
        widget.member.idPelanggan,
        selected.id,
      );
      if (!mounted) return;

      widget.onMemberUpdated(res.member);
      widget.onVoucherCreated?.call();
      setState(() => _selectedMenuId = '');

      await BarcodeModal.show(
        context,
        kodeVoucher: res.voucher.kodeVoucher,
        namaMenu: res.voucher.menu.nama,
      );
      await _refreshData();
    } catch (err) {
      if (!mounted) return;
      widget.onShowAlert(
        'Gagal Menukar Poin',
        err.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final selected = _selectedMenu;
    final poinButuh = selected?.harga ?? 0;
    final poinDimiliki = widget.member.poin;

    final menuOptions = _availableMenus
        .map((m) => ComboOption<MenuModel>(value: m.id, data: m))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'TUKAR POIN',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Tukar poin Anda dengan voucher',
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: c.cardDecoration,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ID & NAMA MEMBER',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: c.mutedAlt,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.member.idPelanggan} - ${widget.member.nama}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: c.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFD9321F), Color(0xFF9E1F11)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(217, 50, 31, 0.24),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'POIN AKTIF ANDA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                            color: Color(0xFFFDE3A7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatNumber(poinDimiliki)} Poin',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            height: 1.35,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: c.cardDecoration,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL AKUMULASI POIN',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                            color: c.mutedAlt,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatNumber(widget.member.akumulasiPoin)} Poin',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            height: 1.35,
                            color: c.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: c.cardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tukar Poin dengan Menu Pilihan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: c.inkWarm,
                  ),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: c.divider),
                const SizedBox(height: 14),
                Text(
                  'Pilih Menu:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: c.label,
                  ),
                ),
                const SizedBox(height: 6),
                ComboSelect<MenuModel>(
                  options: menuOptions,
                  value: _selectedMenuId,
                  onChange: (val) => setState(() => _selectedMenuId = val),
                  placeholder: '-- Pilih Menu untuk Ditukar --',
                  listFormatter: (m) =>
                      '${m.nama} — ${formatNumber(m.harga)} Poin (${formatRupiah(m.harga)})',
                  buttonFormatter: (m) =>
                      '${m.nama} (${formatNumber(m.harga)} Poin)',
                ),
                const SizedBox(height: 12),
                Text(
                  'Poin Dibutuhkan:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: c.label,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: c.readonlyBg,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: c.readonlyBorder, width: 1),
                  ),
                  child: Text(
                    selected != null
                        ? '${formatNumber(poinButuh)} Poin (Setara ${formatRupiah(poinButuh)})'
                        : 'Otomatis sesuai harga menu (1 Poin = Rp 1)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected != null
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: selected != null ? c.readonlyText : c.placeholder,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Status Poin:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: c.label,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  selected == null
                      ? 'Silakan pilih menu terlebih dahulu'
                      : poinDimiliki >= poinButuh
                          ? 'Poin mencukupi! Estimasi sisa poin Anda setelah ditukar: ${formatNumber(poinDimiliki - poinButuh)} Poin'
                          : 'Poin belum cukup (Kurang ${formatNumber(poinButuh - poinDimiliki)} Poin lagi)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: selected == null
                        ? c.mutedAlt
                        : poinDimiliki >= poinButuh
                            ? c.greenText
                            : c.redText,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _handleTukarPoin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _submitting
                          ? 'Memproses...'
                          : 'Tukar Poin & Tampilkan Barcode',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: _loading ? null : _refreshData,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: c.secBtnBg,
                      foregroundColor: c.secBtnText,
                      side: BorderSide(color: c.secBtnBorder, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _loading ? 'Memuat...' : 'Refresh Poin',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
