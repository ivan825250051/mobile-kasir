import 'dart:convert';
import 'package:postgres/postgres.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/member_model.dart';
import '../utils/db.dart';
import '../utils/format.dart';
import '../utils/password.dart';

class AuthController {
  static const String _sessionStorageKey = 'rockpizza_saved_member';

  Future<void> saveSession(MemberModel member) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode({
        'id_pelanggan': member.idPelanggan,
        'nama': member.nama,
        'no_meja': member.noMeja,
        'poin': member.poin,
        'akumulasi_poin': member.akumulasiPoin,
      });
      await prefs.setString(_sessionStorageKey, jsonStr);
    } catch (_) {}
  }

  Future<MemberModel?> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionStorageKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final member = MemberModel.fromMap(decoded);
      if (member.idPelanggan.trim().isEmpty) return null;
      return member;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionStorageKey);
    } catch (_) {}
  }

  Future<MemberModel> loginMember(
    String idMemberInput,
    String passwordInput,
  ) async {
    final cleanId = idMemberInput.trim();
    final cleanPass = passwordInput.trim();

    if (!isValidMemberId(cleanId)) {
      throw Exception(
        'Masukkan 4 angka ID Member setelah MBR- (contoh: MBR-0001)!',
      );
    }
    if (cleanId.isEmpty || cleanPass.isEmpty) {
      throw Exception('ID/Username dan Password wajib diisi!');
    }

    final rows = await DbHelper.query(
      '''
      SELECT id_pelanggan, nama, password, no_meja, poin, akumulasi_poin
      FROM public.pelanggan
      WHERE UPPER(id_pelanggan) = UPPER(@id)
      ''',
      {'id': cleanId},
    );

    if (rows.isEmpty) {
      throw Exception('ID Member atau Password salah!');
    }

    final row = rows.first;
    final dbPass = row['password']?.toString();
    if (!PasswordUtil.verifyPassword(cleanPass, dbPass)) {
      throw Exception('ID Member atau Password salah!');
    }

    return MemberModel.fromMap(row);
  }

  Future<String> registerMember({
    required String idPelanggan,
    required String namaMember,
    required String password,
    required String confirmPassword,
  }) async {
    final cleanId = idPelanggan.trim().toUpperCase();
    final cleanNama = namaMember.trim();
    final cleanPass = password.trim();
    final cleanConfirm = confirmPassword.trim();

    if (!isValidMemberId(cleanId)) {
      throw Exception(
        'Masukkan 4 angka ID Member setelah MBR- (contoh: MBR-0001)!',
      );
    }
    if (cleanId.isEmpty || cleanPass.isEmpty) {
      throw Exception('ID/Username dan Password wajib diisi!');
    }
    if (cleanNama.isEmpty || cleanConfirm.isEmpty) {
      throw Exception('Nama Member dan Konfirmasi Password wajib diisi!');
    }
    if (cleanPass != cleanConfirm) {
      throw Exception('Konfirmasi password member tidak cocok!');
    }

    final hashed = PasswordUtil.hashIfNeeded(cleanPass);

    try {
      await DbHelper.query(
        '''
        INSERT INTO public.pelanggan
          (id_pelanggan, nama, password, no_meja, poin, akumulasi_poin)
        VALUES (@id, @nama, @pass, NULL, 0, 0)
        ''',
        {
          'id': cleanId,
          'nama': cleanNama,
          'pass': hashed,
        },
      );
      return cleanId;
    } on ServerException catch (err) {
      if (err.code == '23505') {
        throw Exception('Gagal daftar: ID Member sudah terdaftar!');
      }
      throw Exception('Database Error: ${err.message}');
    } catch (err) {
      final msg = err.toString();
      if (msg.contains('23505')) {
        throw Exception('Gagal daftar: ID Member sudah terdaftar!');
      }
      rethrow;
    }
  }

  Future<String> generateMemberId() async {
    final rows = await DbHelper.query(
      '''
      SELECT COALESCE(MAX(CAST(
        NULLIF(regexp_replace(SUBSTRING(UPPER(TRIM(id_pelanggan)) FROM 5), '[^0-9]', '', 'g'), '')
        AS BIGINT)), 0) AS max_num
      FROM public.pelanggan
      WHERE UPPER(TRIM(id_pelanggan)) LIKE 'MBR-%'
      ''',
    );
    final rawMax = rows.isNotEmpty ? rows.first['max_num'] : 0;
    final maxNum = int.tryParse(rawMax?.toString() ?? '0') ?? 0;
    return 'MBR-${(maxNum + 1).toString().padLeft(4, '0')}';
  }

  Future<MemberModel?> cariMember(String idPelanggan) async {
    final cleanId = idPelanggan.trim();
    if (cleanId.isEmpty) return null;

    final rows = await DbHelper.query(
      '''
      SELECT id_pelanggan, nama, no_meja, poin, akumulasi_poin
      FROM public.pelanggan
      WHERE UPPER(id_pelanggan) = UPPER(@id)
      ''',
      {'id': cleanId},
    );
    if (rows.isEmpty) return null;
    return MemberModel.fromMap(rows.first);
  }
}
