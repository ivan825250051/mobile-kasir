import '../models/struk_model.dart';
import '../utils/db.dart';

class StrukController {
  static bool _sudahDiambilChecked = false;

  Future<void> _ensureSudahDiambilColumn() async {
    if (_sudahDiambilChecked) return;
    _sudahDiambilChecked = true;
    try {
      await DbHelper.query(
        'ALTER TABLE public.struk ADD COLUMN IF NOT EXISTS sudah_diambil boolean DEFAULT false',
      );
    } catch (_) {}
  }

  Future<List<StrukModel>> getStrukByMember(String idPelanggan) async {
    final cleanId = idPelanggan.trim();
    if (cleanId.isEmpty) return [];

    await _ensureSudahDiambilColumn();

    final results = await Future.wait([
      DbHelper.query(
        '''
        SELECT i.id_transaksi, i.id_menu, i.nama_menu, i.harga_satuan, i.jumlah, i.subtotal
        FROM public.item_pesanan i
        JOIN public.struk s ON i.id_transaksi = s.id_transaksi
        WHERE UPPER(TRIM(COALESCE(s.id_pelanggan, ''))) = UPPER(@id)
        ORDER BY i.id_item ASC
        ''',
        {'id': cleanId},
      ),
      DbHelper.query(
        '''
        SELECT id_transaksi,
               to_char(waktu, 'YYYY-MM-DD HH24:MI:SS') AS waktu_str,
               username_kasir, id_pelanggan, nama_pelanggan,
               no_meja, is_member, total_harga, poin_didapat,
               COALESCE(sudah_diambil, false) AS sudah_diambil
        FROM public.struk
        WHERE UPPER(TRIM(COALESCE(id_pelanggan, ''))) = UPPER(@id)
        ORDER BY waktu DESC
        ''',
        {'id': cleanId},
      ),
    ]);

    final itemRows = results[0];
    final strukRows = results[1];

    final itemsByTrx = <String, List<ItemPesananModel>>{};
    for (final row in itemRows) {
      final trxId = (row['id_transaksi'] ?? '').toString();
      itemsByTrx
          .putIfAbsent(trxId, () => [])
          .add(ItemPesananModel.fromMap(row));
    }

    return strukRows.map((row) {
      final trxId = (row['id_transaksi'] ?? '').toString();
      return StrukModel.fromMap(row, itemsByTrx[trxId] ?? []);
    }).toList();
  }
}
