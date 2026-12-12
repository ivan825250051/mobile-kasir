class MenuModel {
  final String id;
  final String nama;
  final int harga;
  final String deskripsi;
  final bool statusTersedia;
  final String tipe;
  final String kategori;
  final String daftarMenu;

  const MenuModel({
    required this.id,
    required this.nama,
    required this.harga,
    required this.deskripsi,
    required this.statusTersedia,
    required this.tipe,
    required this.kategori,
    required this.daftarMenu,
  });

  bool get isPaket => tipe == 'Paket' || id.toUpperCase().startsWith('P');

  factory MenuModel.fromMap(
    Map<String, dynamic> row, {
    String namaKey = 'nama',
  }) {
    final id = (row['id'] ?? '').toString();
    final daftarMenuRaw = row['daftar_menu'];
    final isPaket = id.toUpperCase().startsWith('P') || daftarMenuRaw != null;

    return MenuModel(
      id: id,
      nama: (row[namaKey] ?? '').toString(),
      harga: _toInt(row['harga']),
      deskripsi: (row['deskripsi'] ?? '').toString(),
      statusTersedia: row['status_tersedia'] == true,
      tipe: isPaket ? 'Paket' : 'Satuan',
      kategori: isPaket ? '' : (row['kategori'] ?? '').toString(),
      daftarMenu: isPaket ? (daftarMenuRaw ?? '').toString() : '',
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.round();
    return double.tryParse(value.toString())?.round() ?? 0;
  }
}
