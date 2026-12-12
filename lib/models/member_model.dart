class MemberModel {
  final String idPelanggan;
  final String nama;
  final int noMeja;
  final int poin;
  final int akumulasiPoin;

  const MemberModel({
    required this.idPelanggan,
    required this.nama,
    required this.noMeja,
    required this.poin,
    required this.akumulasiPoin,
  });

  factory MemberModel.fromMap(Map<String, dynamic> row) {
    return MemberModel(
      idPelanggan: (row['id_pelanggan'] ?? '').toString(),
      nama: (row['nama'] ?? '').toString(),
      noMeja: _toInt(row['no_meja']),
      poin: _toInt(row['poin']),
      akumulasiPoin: _toInt(row['akumulasi_poin']),
    );
  }

  MemberModel copyWith({
    String? idPelanggan,
    String? nama,
    int? noMeja,
    int? poin,
    int? akumulasiPoin,
  }) {
    return MemberModel(
      idPelanggan: idPelanggan ?? this.idPelanggan,
      nama: nama ?? this.nama,
      noMeja: noMeja ?? this.noMeja,
      poin: poin ?? this.poin,
      akumulasiPoin: akumulasiPoin ?? this.akumulasiPoin,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.round();
    return double.tryParse(value.toString())?.round() ?? 0;
  }
}
