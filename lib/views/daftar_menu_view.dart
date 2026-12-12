import 'package:flutter/material.dart';
import '../controllers/menu_controller.dart';
import '../models/menu_model.dart';
import '../utils/format.dart';
import '../widgets/rp_theme.dart';

class DaftarMenuView extends StatefulWidget {
  final void Function(String title, String msg) onShowAlert;

  const DaftarMenuView({
    super.key,
    required this.onShowAlert,
  });

  @override
  State<DaftarMenuView> createState() => _DaftarMenuViewState();
}

class _DaftarMenuViewState extends State<DaftarMenuView> {
  final RpMenuController _menuController = RpMenuController();
  final TextEditingController _searchController = TextEditingController();

  List<MenuModel> _menus = [];
  String _search = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    if (mounted) setState(() => _loading = true);
    try {
      final list = await _menuController.getAllMenu();
      if (!mounted) return;
      setState(() => _menus = list);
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
    final satuanNameMap = <String, String>{
      for (final m in _menus) m.id.trim().toUpperCase(): m.nama,
    };

    final lower = _search.trim().toLowerCase();
    final rows = _menus
        .map((menu) {
          final infoSpesifik =
              _menuController.formatInfoSpesifik(menu, satuanNameMap);
          final searchKey =
              '${menu.tipe} ${menu.nama} ${menu.deskripsi} $infoSpesifik'
                  .toLowerCase();
          return (menu: menu, infoSpesifik: infoSpesifik, searchKey: searchKey);
        })
        .where((r) => lower.isEmpty || r.searchKey.contains(lower))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'DAFTAR MENU RESTORAN',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Informasi lengkap rincian menu di Rock Pizza!',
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
                    hintText: 'Cari nama menu / kategori...',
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
          ...rows
              .map((item) => _buildMenuCard(c, item.menu, item.infoSpesifik)),
        ],
      ),
    );
  }

  Widget _buildMenuCard(RpColors c, MenuModel menu, String infoSpesifik) {
    final tipeBg = c.isDark ? const Color(0xFF332721) : const Color(0xFFF5ECE1);
    final tipeText =
        c.isDark ? const Color(0xFFE8D8C8) : const Color(0xFF5C3D2E);
    final katBg = c.isDark ? const Color(0xFF2B221D) : const Color(0xFFFAF6F0);
    final katBorder =
        c.isDark ? const Color(0xFF42332B) : const Color(0xFFE7DACA);
    final katText =
        c.isDark ? const Color(0xFFC9B4A4) : const Color(0xFF755B4C);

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
                      menu.nama.isNotEmpty ? menu.nama : '-',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: tipeBg,
                            borderRadius: BorderRadius.circular(6),
                            border:
                                Border.all(color: c.readonlyBorder, width: 1),
                          ),
                          child: Text(
                            menu.tipe,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: tipeText,
                            ),
                          ),
                        ),
                        if (!menu.isPaket)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: katBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: katBorder, width: 1),
                            ),
                            child: Text(
                              menu.kategori.isNotEmpty ? menu.kategori : '-',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: katText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatRupiah(menu.harga),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: c.priceAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color:
                          menu.statusTersedia ? c.badgeGreenBg : c.badgeRedBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: menu.statusTersedia
                            ? c.badgeGreenBorder
                            : c.badgeRedBorder,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      menu.statusTersedia ? 'Tersedia' : 'Habis',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: menu.statusTersedia
                            ? c.badgeGreenText
                            : c.badgeRedText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.dividerSoft, width: 1)),
            ),
            child: Text(
              menu.deskripsi.isNotEmpty ? menu.deskripsi : '-',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: c.inkSecondary,
              ),
            ),
          ),
          if (menu.isPaket) ...[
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
                    'ISI PAKET',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                      color: c.mutedAlt,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    infoSpesifik,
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
          ],
        ],
      ),
    );
  }
}
