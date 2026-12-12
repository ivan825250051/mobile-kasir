import 'menu_model.dart';

class VoucherModel {
  final String kodeVoucher;
  final String idMenu;
  final MenuModel menu;
  final bool isUsed;
  final String? idPelanggan;
  final String? namaPelanggan;

  const VoucherModel({
    required this.kodeVoucher,
    required this.idMenu,
    required this.menu,
    required this.isUsed,
    this.idPelanggan,
    this.namaPelanggan,
  });

  factory VoucherModel.fromMap(Map<String, dynamic> row) {
    final menu = MenuModel.fromMap(row, namaKey: 'menu_nama');
    final rawIdPel = row['id_pelanggan']?.toString().trim();

    return VoucherModel(
      kodeVoucher: (row['kode_voucher'] ?? '').toString(),
      idMenu: menu.id,
      menu: menu,
      isUsed: row['is_used'] == true,
      idPelanggan: (rawIdPel != null && rawIdPel.isNotEmpty) ? rawIdPel : null,
      namaPelanggan: row['nama']?.toString(),
    );
  }
}
