import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:sqflite_sqlcipher/sqflite.dart';

import '../constants/app_constants.dart';

/// SQLCipher 日志库还原 —— 等价 ub/b.java (data_log.db) + datasync (data_sync.db)。
///
/// 原 app 使用改造版 sqlcipher (net.sqlcipher.HumanSQLiteOpenHelper)，
/// 密钥为硬编码常量（见 AppConstants.logDbPassword / syncDbPassword）。
/// 表结构:
///   log_data / net_log_data: id PK, event_id varchar(255), content text, status varchar(20) DEFAULT 0
///   data_info:               id PK, content, data_version, status
class LogDatabase {
  LogDatabase._(this._db);

  final Database _db;
  static LogDatabase? _instance;

  static Future<LogDatabase> instance() async {
    return _instance ??= LogDatabase._(await _open());
  }

  static Future<Database> _open() async {
    // 原 app: context.getFilesDir()/0/data_log.db —— Android filesDir 对应
    // path_provider 的 getApplicationSupportDirectory（app_flutter 是另一目录）。
    final dir = await getApplicationSupportDirectory();
    final path = p.join(dir.path, '0', AppConstants.logDbName);
    return openDatabase(
      path,
      password: AppConstants.logDbPassword,
      version: 1,
      singleInstance: true,
      onCreate: (db, version) async {
        await db.execute(
            'CREATE TABLE log_data(id integer primary key autoincrement, '
            'event_id varchar(255) not null, content text, '
            'status varchar(20) DEFAULT 0);');
        await db.execute(
            'CREATE TABLE net_log_data(id integer primary key autoincrement, '
            'event_id varchar(255) not null, content text, '
            'status varchar(20) DEFAULT 0);');
      },
    );
  }

  /// 事件上报本地缓存（真正上报走 report/batch_log 模块）。
  Future<void> insertLog(String eventId, String content,
      {bool network = false}) async {
    await _db.insert(
        network ? 'net_log_data' : 'log_data',
        {'event_id': eventId, 'content': content, 'status': '0'});
  }

  Future<List<Map<String, Object?>>> pendingLogs({bool network = false}) async {
    return _db.query(network ? 'net_log_data' : 'log_data',
        where: 'status = ?', whereArgs: ['0'], limit: 100);
  }

  Future<void> markUploaded(int id, {bool network = false}) async {
    await _db.update(network ? 'net_log_data' : 'log_data', {'status': '1'},
        where: 'id = ?', whereArgs: [id]);
  }
}
