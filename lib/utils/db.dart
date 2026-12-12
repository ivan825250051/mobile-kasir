import 'dart:io';
import 'package:postgres/postgres.dart';

typedef DbRow = Map<String, dynamic>;

class DbHelper {
  static const String _host = 'aws-1-ap-southeast-1.pooler.supabase.com';
  static const int _port = 5432;
  static const String _database = 'postgres';
  static const String _username = 'postgres.shbfmibdhhgfudpcookh';
  static const String _password = 'PBOserubangetLOH:3!';

  static Pool<void>? _pool;

  static Pool<void> _getPool() {
    _pool ??= Pool<void>.withEndpoints(
      [
        Endpoint(
          host: _host,
          port: _port,
          database: _database,
          username: _username,
          password: _password,
        ),
      ],
      settings: PoolSettings(
        maxConnectionCount: 5,
        sslMode: SslMode.require,
        timeZone: 'Asia/Jakarta',
        connectTimeout: const Duration(seconds: 10),
        queryTimeout: const Duration(seconds: 20),
      ),
    );
    return _pool!;
  }

  static Future<void> _resetPool() async {
    final old = _pool;
    _pool = null;
    try {
      await old?.close();
    } catch (_) {}
  }

  static bool _isTransient(Object err) {
    if (err is SocketException) return true;
    final msg = err.toString();
    return msg.contains('Connection is not open') ||
        msg.contains('Connection terminated') ||
        msg.contains('terminating connection') ||
        msg.contains('Broken pipe') ||
        msg.contains('Connection reset') ||
        msg.contains('timed out');
  }

  static Future<List<DbRow>> query(
    String sql, [
    Map<String, dynamic>? params,
  ]) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final result = await _getPool().execute(
          Sql.named(sql),
          parameters: params,
        );
        return result.map((row) => row.toColumnMap()).toList();
      } catch (err) {
        if (attempt == 0 && _isTransient(err)) {
          await _resetPool();
          continue;
        }
        rethrow;
      }
    }
    return [];
  }

  static Future<T> withTransaction<T>(
    Future<T> Function(TxSession session) fn,
  ) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        return await _getPool().runTx(fn);
      } catch (err) {
        if (attempt == 0 && _isTransient(err)) {
          await _resetPool();
          continue;
        }
        rethrow;
      }
    }
    throw Exception('Gagal memulai transaksi database');
  }

  static int? nullablePositiveInt(int? value) {
    if (value != null && value > 0) return value;
    return null;
  }

  static String? nullableString(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == '-') return null;
    return trimmed;
  }
}
