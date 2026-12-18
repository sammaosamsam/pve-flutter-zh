import 'package:material_ui/material_ui.dart';
import 'package:proxmox_login_manager/proxmox_general_settings_form.dart';
import 'package:pve_flutter_frontend/utils/links.dart';
import 'package:pve_flutter_frontend/widgets/pve_app_bar.dart';

class PveSettingsPage extends StatelessWidget {
  static final routePath = '/settings';

  const PveSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PveAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProxmoxGeneralSettingsForm(),
            _PveSettingsSection(
              sectionTitle: '法律信息',
              items: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('隐私政策'),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _launchUrl(
                    url: Links.privacyPolicyUrl,
                    onFailure: () {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('无法打开隐私政策。'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            _PveSettingsSection(
              sectionTitle: '帮助',
              items: [
                ListTile(
                  leading: Icon(Icons.web),
                  trailing: const Icon(Icons.open_in_new),
                  title: const Text('Proxmox 论坛'),
                  onTap: () => _launchUrl(
                    url: Links.proxmoxForum,
                    onFailure: () {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('无法打开论坛。')),
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.bug_report_outlined),
                  trailing: const Icon(Icons.open_in_new),
                  title: const Text('报告问题'),
                  onTap: () => _launchUrl(
                    url: Links.bugzillaUri,
                    onFailure: () {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('无法打开 Bugzilla。'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl({
    required Uri url,
    required VoidCallback onFailure,
  }) async {
    try {
      await tryLaunchUrl(url);
    } catch (_) {
      onFailure();
    }
  }
}

class _PveSettingsSection extends StatelessWidget {
  const _PveSettingsSection({required this.sectionTitle, required this.items});

  final String sectionTitle;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: Text(
            sectionTitle,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        ...items,
      ],
    );
  }
}
