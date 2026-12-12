class ItemPesananModel {
  final String idMenu;
  final String namaMenu;
  final int hargaSatuan;
  final int jumlah;
  final int subtotal;
  final bool isGratis;

  const ItemPesananModel({
    required this.idMenu,
    required this.namaMenu,
    required this.hargaSatuan,
    required this.jumlah,
    required this.subtotal,
    required this.isGratis,
  });

  factory ItemPesananModel.fromMap(Map<String, dynamic> row) {
    final nama = (row['nama_menu'] ?? 'Item Menu').toString();
    final harga = _toInt(row['harga_satuan']);
    final jumlah = _toInt(row['jumlah']);
    final subtotal =
        row['subtotal'] != null ? _toInt(row['subtotal']) : harga * jumlah;
    final gratis = subtotal == 0 || nama.toLowerCase().contains('voucher');

    return ItemPesananModel(
      idMenu: (row['id_menu'] ?? '').toString(),
      namaMenu: nama,
      hargaSatuan: harga,
      jumlah: jumlah,
      subtotal: subtotal,
      isGratis: gratis,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.round();
    return double.tryParse(value.toString())?.round() ?? 0;
  }
}

class StrukModel {
  final String idTransaksi;
  final String waktu;
  final String usernameKasir;
  final String idPelanggan;
  final String namaPelanggan;
  final String formattedPelanggan;
  final String ringkasanPesanan;
  final int noMeja;
  final bool isMember;
  final int totalHarga;
  final int poinDidapat;
  final bool sudahDiambil;
  final List<ItemPesananModel> daftarPesanan;

  const StrukModel({
    required this.idTransaksi,
    required this.waktu,
    required this.usernameKasir,
    required this.idPelanggan,
    required this.namaPelanggan,
    required this.formattedPelanggan,
    required this.ringkasanPesanan,
    required this.noMeja,
    required this.isMember,
    required this.totalHarga,
    required this.poinDidapat,
    required this.sudahDiambil,
    required this.daftarPesanan,
  });

  factory StrukModel.fromMap(
    Map<String, dynamic> row,
    List<ItemPesananModel> items,
  ) {
    final rawIdPel = (row['id_pelanggan'] ?? '').toString().trim();
    final idPelValid =
        (rawIdPel.isNotEmpty && rawIdPel != '-') ? rawIdPel : '-';
    final nama = (row['nama_pelanggan'] ?? '').toString().trim();
    final displayNama = nama.isNotEmpty ? nama : 'Pelanggan Umum';
    final noMeja = ItemPesananModel._toInt(row['no_meja']);
    final formatted =
        noMeja > 0 ? '$displayNama (Meja $noMeja)' : '$displayNama (Takeaway)';
    final ringkasan = items.isEmpty
        ? '-'
        : items.map((i) => '${i.namaMenu} x${i.jumlah}').join(', ');

    return StrukModel(
      idTransaksi: (row['id_transaksi'] ?? '').toString(),
      waktu: (row['waktu_str'] ?? '-').toString(),
      usernameKasir: (row['username_kasir'] ?? '-').toString(),
      idPelanggan: idPelValid,
      namaPelanggan: displayNama,
      formattedPelanggan: formatted,
      ringkasanPesanan: ringkasan,
      noMeja: noMeja,
      isMember: idPelValid != '-',
      totalHarga: ItemPesananModel._toInt(row['total_harga']),
      poinDidapat: ItemPesananModel._toInt(row['poin_didapat']),
      sudahDiambil: row['sudah_diambil'] == true,
      daftarPesanan: items,
    );
  }
}
