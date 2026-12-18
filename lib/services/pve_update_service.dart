import 'dart:convert';
import 'dart:io';

/// 仓库 update.json 的内容结构
class PveUpdateInfo {
  const PveUpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.releaseUrl,
    this.apkUrl,
    this.changelog = const <String>[],
    this.publishedAt,
  });

  final int versionCode;
  final String versionName;
  final String releaseUrl;
  final String? apkUrl;
  final List<String> changelog;
  final String? publishedAt;

  static PveUpdateInfo? tryParse(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final code = map['versionCode'];
      if (code is! int) return null;
      final name = map['versionName'];
      final url = map['releaseUrl'];
      if (name is! String || url is! String) return null;
      final changelog = <String>[];
      final rawLog = map['changelog'];
      if (rawLog is List) {
        for (final line in rawLog) {
          if (line is String && line.trim().isNotEmpty) changelog.add(line.trim());
        }
      }
      return PveUpdateInfo(
        versionCode: code,
        versionName: name,
        releaseUrl: url,
        apkUrl: map['apkUrl'] is String ? map['apkUrl'] as String : null,
        changelog: changelog,
        publishedAt: map['publishedAt'] is String ? map['publishedAt'] as String : null,
      );
    } catch (_) {
      return null;
    }
  }
}

/// 从仓库拉取 update.json。
///
/// 依次尝试 jsDelivr（国内一般可达）与 raw.githubusercontent，
/// 任一成功即返回；全部失败返回 null，由界面提示"检查失败"。
class PveUpdateService {
  static const List<String> _sources = <String>[
    'https://cdn.jsdelivr.net/gh/sammaosamsam/pve-flutter-zh@main/update.json',
    'https://raw.githubusercontent.com/sammaosamsam/pve-flutter-zh/main/update.json',
  ];

  const PveUpdateService();

  Future<PveUpdateInfo?> fetchLatest({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    for (final url in _sources) {
      final info = await _fetchOne(url, timeout);
      if (info != null) return info;
    }
    return null;
  }

  Future<PveUpdateInfo?> _fetchOne(String url, Duration timeout) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      final response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) return null;
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      return PveUpdateInfo.tryParse(body);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
