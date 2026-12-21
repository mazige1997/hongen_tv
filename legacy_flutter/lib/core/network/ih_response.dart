/// IHumanHttpResponse 还原 —— com/ihuman/sdk/lib/network/core/bean/。
/// BaseResponse {code:int(-1默认), message:String}; isSuccess() = code == 0。
/// IHumanHttpResponse {result:T}。现网实测字段为 "result"（兼容 "data"）。
class IHResponse {
  final int code;
  final String message;
  final dynamic result;
  final dynamic raw;

  const IHResponse(this.code, this.message, this.result, [this.raw]);

  bool get isSuccess => code == 0;

  /// 兼容别名：UI 层沿用的 .data 等价于现网字段 .result。
  dynamic get data => result;

  /// code 字段健壮解析（int / double / 纯数字字符串；非法 -> -1）。
  static int parseCode(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw) ?? -1;
    return -1;
  }

  @override
  String toString() => 'IHResponse(code=$code, message=$message)';

  /// 从 dio Response 解析（等价 h7.c$a 拦截器的解析）。
  static IHResponse from(Map<String, dynamic>? json, {int httpStatus = 200}) {
    if (httpStatus != 200) {
      return IHResponse(-httpStatus, 'http $httpStatus', null, json);
    }
    if (json == null) return const IHResponse(-1, 'invalid json', null);
    final code = parseCode(json['code']);
    final data = json['result'] ?? json['data'];
    return IHResponse(
        code,
        json['message']?.toString() ?? '',
        data,
        json);
  }
}
