import '../models/menu_model.dart';
import '../utils/db.dart';

class RpMenuController {
  Future<List<MenuModel>> getAllMenu() async {
    final rows = await DbHelper.query(
      '''
      SELECT m.id, m.nama, m.harga, m.deskripsi, m.status_tersedia,
             ms.kategori, mp.daftar_menu
      FROM public.menu m
      LEFT JOIN public.menu_satuan ms ON m.id = ms.id_menu
      LEFT JOIN public.menu_paket mp ON m.id = mp.id_menu
      ORDER BY m.id ASC
      ''',
    );
    return rows.map((row) => MenuModel.fromMap(row)).toList();
  }

  String formatInfoSpesifik(
    MenuModel menu,
    Map<String, String> satuanNameMap,
  ) {
    if (menu.isPaket) {
      final parts = menu.daftarMenu
          .split(RegExp(r'[;,]'))
          .map((c) => c.trim().toUpperCase())
          .where((c) => c.isNotEmpty)
          .toList();
      if (parts.isEmpty) return '-';
      return parts.map((code) => '• ${satuanNameMap[code] ?? code}').join('\n');
    }
    return menu.kategori.isNotEmpty ? menu.kategori : '-';
  }
}
