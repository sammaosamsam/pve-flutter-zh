import 'package:material_ui/material_ui.dart';
import 'package:pve_flutter_frontend/utils/links.dart';

class PveSubscriptionAlertDialog extends StatelessWidget {
  const PveSubscriptionAlertDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('订阅'),
      content: const Text(
        '一个或多个节点没有有效的订阅。\n\n'
        'Proxmox 团队一直努力确保您使用的是最佳'
        '软件，并获得稳定的更新与安全增强，'
        '以及快速的企业级支持。\n\n请考虑购买订阅。',
      ),
      actions: [
        TextButton(
          onPressed: () async {
            try {
              await tryLaunchUrl(Links.pvePricing);
            } catch (_) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('无法打开订阅页面')));
            }
          },
          child: const Text('获取订阅'),
        ),
      ],
    );
  }
}
