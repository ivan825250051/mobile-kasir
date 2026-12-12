import 'dart:math';
import 'package:postgres/postgres.dart';
import '../models/member_model.dart';
import '../models/menu_model.dart';
import '../models/voucher_model.dart';
import '../utils/db.dart';
import '../utils/format.dart';

class TukarPoinResult {
  final VoucherModel voucher;
  final MemberModel member;

  const TukarPoinResult({
    required this.voucher,
    required this.member,
  });
}

class VoucherController {
  static bool _ownerColumnChecked = false;

  static const String _baseVoucherSelect = '''
    SELECT v.kode_voucher, v.is_used, v.id_pelanggan,
           m.id, m.nama AS menu_nama, m.harga, m.deskripsi, m.status_tersedia,
           ms.kategori, mp.daftar_menu,
           p.nama, p.no_meja, p.poin, p.akumulasi_poin
    FROM public.voucher v
    JOIN public.menu m ON UPPER(v.id_menu) = UPPER(m.id)
    LEFT JOIN public.menu_satuan ms ON m.id = ms.id_menu
    LEFT JOIN public.menu_paket mp ON m.id = mp.id_menu
    LEFT JOIN public.pelanggan p ON UPPER(v.id_pelanggan) = UPPER(p.id_pelanggan)
  ''';

  Future<void> _ensureOwnerColumn() async {
    if (_ownerColumnChecked) return;
    _ownerColumnChecked = true;
    try {
      await DbHelper.query(
        'ALTER TABLE public.voucher ADD COLUMN IF NOT EXISTS id_pelanggan character varying(32)',
      );
    } catch (_) {}
  }

  Future<List<VoucherModel>> getVouchersByMember(String idPelanggan) async {
    final cleanId = idPelanggan.trim();
    if (cleanId.isEmpty) return [];

    await _ensureOwnerColumn();
    final rows = await DbHelper.query(
      '''
      $_baseVoucherSelect
      WHERE UPPER(TRIM(COALESCE(v.id_pelanggan, ''))) = UPPER(@id)
      ORDER BY v.kode_voucher ASC
      ''',
      {'id': cleanId},
    );

    return rows
        .map((row) => VoucherModel.fromMap(row))
        .where((v) => v.kodeVoucher.trim().isNotEmpty)
        .toList();
  }

  Future<TukarPoinResult> tukarPoinKeVoucher(
    String idPelanggan,
    String idMenu,
  ) async {
    final cleanPel = idPelanggan.trim();
    final cleanMenu = idMenu.trim();

    if (cleanPel.isEmpty) {
      throw Exception('Sesi member tidak ditemukan, Silakan login ulang');
    }
    if (cleanMenu.isEmpty) {
      throw Exception('Silakan pilih menu yang ingin ditukar terlebih dahulu!');
    }

    await _ensureOwnerColumn();

    return DbHelper.withTransaction((tx) async {
      final memRes = await tx.execute(
        Sql.named('''
          SELECT id_pelanggan, nama, no_meja, poin, akumulasi_poin
          FROM public.pelanggan
          WHERE UPPER(id_pelanggan) = UPPER(@id)
          FOR UPDATE
        '''),
        parameters: {'id': cleanPel},
      );

      if (memRes.isEmpty) {
        throw Exception('Sesi member tidak ditemukan, Silakan login ulang');
      }
      final memMap = memRes.first.toColumnMap();
      final currentMember = MemberModel.fromMap(memMap);

      final menuRes = await tx.execute(
        Sql.named('''
          SELECT m.id, m.nama, m.harga, m.deskripsi, m.status_tersedia,
                 ms.kategori, mp.daftar_menu
          FROM public.menu m
          LEFT JOIN public.menu_satuan ms ON m.id = ms.id_menu
          LEFT JOIN public.menu_paket mp ON m.id = mp.id_menu
          WHERE m.id = @idMenu
        '''),
        parameters: {'idMenu': cleanMenu},
      );

      if (menuRes.isEmpty) {
        throw Exception('Menu yang dipilih tidak ditemukan.');
      }
      final menuModel = MenuModel.fromMap(menuRes.first.toColumnMap());
      if (!menuModel.statusTersedia) {
        throw Exception('Menu ${menuModel.nama} sedang tidak tersedia.');
      }

      final poinDimiliki = currentMember.poin;
      final poinDitukar = menuModel.harga;
      if (poinDimiliki < poinDitukar) {
        throw Exception(
          'Poin aktif Anda (${formatNumber(poinDimiliki)} Poin) belum mencukupi '
          'untuk menukar ${menuModel.nama} (${formatNumber(poinDitukar)} Poin)',
        );
      }

      final sisaPoin = poinDimiliki - poinDitukar;
      await tx.execute(
        Sql.named(
          'UPDATE public.pelanggan SET poin = @sisa WHERE id_pelanggan = @id',
        ),
        parameters: {
          'sisa': sisaPoin,
          'id': currentMember.idPelanggan,
        },
      );

      final rng = Random();
      String kodeVoucher = '';
      for (int attempt = 0; attempt < 10; attempt++) {
        final rand4 = 1000 + rng.nextInt(9000);
        final candidate = 'VCR-${menuModel.id}-$rand4'.toUpperCase();
        final exists = await tx.execute(
          Sql.named(
            'SELECT 1 FROM public.voucher WHERE UPPER(kode_voucher) = UPPER(@kode)',
          ),
          parameters: {'kode': candidate},
        );
        if (exists.isEmpty) {
          kodeVoucher = candidate;
          break;
        }
      }
      if (kodeVoucher.isEmpty) {
        final ts = DateTime.now().millisecondsSinceEpoch.toString();
        final tail = ts.length >= 4 ? ts.substring(ts.length - 4) : ts;
        kodeVoucher = 'VCR-${menuModel.id}-$tail'.toUpperCase();
      }

      await tx.execute(
        Sql.named('''
          INSERT INTO public.voucher (kode_voucher, id_menu, is_used, id_pelanggan)
          VALUES (@kode, @idMenu, false, @idPel)
        '''),
        parameters: {
          'kode': kodeVoucher,
          'idMenu': menuModel.id,
          'idPel': currentMember.idPelanggan.trim(),
        },
      );

      final updatedMember = currentMember.copyWith(poin: sisaPoin);
      final voucherModel = VoucherModel(
        kodeVoucher: kodeVoucher,
        idMenu: menuModel.id,
        menu: menuModel,
        isUsed: false,
        idPelanggan: currentMember.idPelanggan.trim(),
        namaPelanggan: currentMember.nama,
      );

      return TukarPoinResult(
        voucher: voucherModel,
        member: updatedMember,
      );
    });
  }
}
