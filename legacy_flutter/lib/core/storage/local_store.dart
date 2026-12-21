import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 本地键值存储 —— 等价原 app 的 MMKV 封装 (u8.j) 的持久化职责。
///
/// 原 app 实例: app_extra / group_id_file / ih_sdk_abtest / ih_sdk_operation /
/// ih_sdk_recommend / ih_sdk_statistics_fauna / IHAirCraft / 设备文件。
/// TV 端统一入 SharedPreferences；文件内容可用 MMKVFile 解析原包数据迁移。
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;
  static LocalStore? _instance;

  static Future<LocalStore> instance() async {
    return _instance ??= LocalStore._(await SharedPreferences.getInstance());
  }

  String? get(String key) => _prefs.getString(key);

  Future<void> set(String key, String value) =>
      _prefs.setString(key, value);

  int? getInt(String key) => _prefs.getInt(key);

  Future<void> setInt(String key, int v) => _prefs.setInt(key, v);

  bool getBool(String key, [bool def = false]) => _prefs.getBool(key) ?? def;

  Future<void> setBool(String key, bool v) => _prefs.setBool(key, v);

  T? getJson<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> setJson(String key, Object? value) =>
      _prefs.setString(key, json.encode(value));

  Future<void> remove(String key) => _prefs.remove(key);
}
