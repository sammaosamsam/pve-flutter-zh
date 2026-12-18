import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pve_flutter_frontend/pve_build_info.dart';
import 'package:pve_flutter_frontend/services/pve_update_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// 「关于」页：项目介绍、版本信息、检查更新、开源与免责声明。
///
/// 本项目为非官方衍生版，页面里明确写清与 Proxmox Server Solutions GmbH
/// 无隶属关系，避免使用者误认为官方发布。
class PveAboutPage extends StatefulWidget {
  const PveAboutPage({super.key});

  @override
  State<PveAboutPage> createState() => _PveAboutPageState();
}

enum _UpdateState { idle, checking, upToDate, available, failed }

const Color _kHeroTop = Color(0xFF0C3F4E);
const Color _kHeroBottom = Color(0xFF1E7186);
const Color _kWarnBg = Color(0xFFFDF1DE);
const Color _kWarnBorder = Color(0xFFEFC98F);
const Color _kWarnText = Color(0xFF8A5B12);

class _PveAboutPageState extends State<PveAboutPage> {
  _UpdateState _state = _UpdateState.idle;
  PveUpdateInfo? _latest;

  Future<void> _checkUpdate() async {
    if (_state == _UpdateState.checking) return;
    setState(() {
      _state = _UpdateState.checking;
    });
    final info = await const PveUpdateService().fetchLatest();
    if (!mounted) return;
    if (info == null) {
      setState(() {
        _state = _UpdateState.failed;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('检查更新失败：网络不通或仓库暂时不可达')));
      return;
    }
    setState(() {
      _latest = info;
      _state = info.versionCode > kAppVersionCode
          ? _UpdateState.available
          : _UpdateState.upToDate;
    });
    if (info.versionCode > kAppVersionCode) {
      _showUpdateDialog(info);
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('打不开链接：$url')));
    }
  }

  void _showUpdateDialog(PveUpdateInfo info) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('发现新版本 ${info.versionName}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '当前版本 $kAppVersionName（$kAppVersionCode）',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (info.changelog.isNotEmpty) ...<Widget>[
                const Text(
                  '更新内容',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                ...info.changelog.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('· $line'),
                  ),
                ),
              ] else
                const Text('该版本未提供更新说明。'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('稍后'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              _open(info.apkUrl ?? info.releaseUrl);
            },
            child: const Text('去下载'),
          ),
        ],
      ),
    );
  }

  void _showVersionSheet() {
    final theme = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('版本信息'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _kv('应用名', kAppDisplayName),
            _kv('版本号', '$kAppVersionName（versionCode $kAppVersionCode）'),
            _kv('上游版本', 'Proxmox VE Companion 1.9.5'),
            _kv('许可证', 'AGPL-3.0-or-later'),
            _kv('汉化范围', '37 个 Dart 文件、491 条文案'),
            const SizedBox(height: 6),
            Text(
              '仅修改显示层文案与登录域拼接逻辑，业务逻辑与 API 调用未改动。',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _showSourceSheet() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('开源与致谢'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _linkRow('项目仓库（源码 / Issues）', kProjectRepoUrl),
            _linkRow('全部版本下载（Releases）', kProjectReleasesUrl),
            _linkRow('AGPL-3.0 许可证全文', kProjectLicenseUrl),
            _linkRow('上游项目 proxmox/flutter', kUpstreamUrl),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Widget _kv(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 76,
            child: Text(key, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _linkRow(String text, String url) {
    return InkWell(
      onTap: () => _open(url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const Icon(Icons.open_in_new, size: 16),
          ],
        ),
      ),
    );
  }

  String get _statusText {
    switch (_state) {
      case _UpdateState.idle:
        return '当前 $kAppVersionName（$kAppVersionCode）· 未检查';
      case _UpdateState.checking:
        return '正在检查版本信息…';
      case _UpdateState.upToDate:
        return '当前 $kAppVersionName（$kAppVersionCode）· 已是最新版本';
      case _UpdateState.available:
        return '有新版本 ${_latest?.versionName ?? ''} 可下载';
      case _UpdateState.failed:
        return '检查失败，请确认网络可访问 GitHub';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sheetColor = theme.scaffoldBackgroundColor;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 本页顶部是深青色 hero，状态栏图标要用浅色；离开时恢复深色图标，
      // 其他页面顶部是浅色 AppBar，否则图标会看不见。
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _kHeroTop,
        body: Column(
          children: <Widget>[
            _hero(context),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: sheetColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  children: <Widget>[
                    _officialBanner(),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _state == _UpdateState.checking
                            ? null
                            : _checkUpdate,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF14667A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: _state == _UpdateState.checking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                '检查更新',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    if (_state == _UpdateState.available &&
                        _latest != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '${_latest!.versionName} 更新内容',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._latest!.changelog.map(
                                (line) => Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Text(
                                    '· $line',
                                    style: const TextStyle(height: 1.4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: <Widget>[
                          _tile(
                            icon: Icons.sync,
                            title: '更新状态',
                            subtitle: _statusText,
                            onTap: _checkUpdate,
                          ),
                          const Divider(height: 1, indent: 56),
                          _tile(
                            icon: Icons.list_alt,
                            title: '版本信息',
                            subtitle: 'AGPL-3.0-or-later · 汉化 37 文件 / 491 条文案',
                            onTap: _showVersionSheet,
                          ),
                          const Divider(height: 1, indent: 56),
                          _tile(
                            icon: Icons.north_east,
                            title: '项目仓库与下载',
                            subtitle: 'GitHub：sammaosamsam/pve-flutter-zh',
                            onTap: _showSourceSheet,
                          ),
                          const Divider(height: 1, indent: 56),
                          _tile(
                            icon: Icons.copyright,
                            title: '开源许可证',
                            subtitle: 'AGPL-3.0 全文与修改声明',
                            onTap: () => _open(kProjectLicenseUrl),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              '这是什么',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Proxmox VE 官方手机客户端（Proxmox VE Companion）的简体中文本地化版本。'
                              '官方客户端至今只有英文界面，本版把主要页面做了中文，'
                              '并修复了官方版本登录时重复拼接域名导致 401 失败的问题。'
                              '仅修改显示层文案与登录参数拼接，业务逻辑与 API 调用未改动。',
                              style: const TextStyle(
                                height: 1.55,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '本项目为个人作品，与 Proxmox Server Solutions GmbH 无任何隶属、'
                              '赞助或背书关系，不代表官方立场。“Proxmox”、“Proxmox VE” 是其注册商标，'
                              '界面内标识仅用于说明本客户端所连接的软件产品。',
                              style: TextStyle(
                                height: 1.55,
                                fontSize: 12.5,
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        '非官方项目 · 使用风险自负',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color?.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18, top + 12, 18, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[_kHeroTop, _kHeroBottom],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '关于',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Column(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/app_icon_zh.png',
                    width: 66,
                    height: 66,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  kAppDisplayName,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$kAppVersionName · 基于 Proxmox VE Companion 1.9.5',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _officialBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: _kWarnBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kWarnBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline, size: 17, color: _kWarnText),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '非官方简体中文衍生版，与 Proxmox Server Solutions GmbH 无隶属或背书关系。',
              style: TextStyle(fontSize: 13, height: 1.45, color: _kWarnText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 22, color: const Color(0xFF14667A)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
