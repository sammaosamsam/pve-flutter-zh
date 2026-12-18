import 'package:material_ui/material_ui.dart';
import 'package:pve_flutter_frontend/utils/links.dart';

class PveHelpIconButton extends StatelessWidget {
  final String? docPath;

  final Uri baseUrl;

  const PveHelpIconButton({super.key, required this.baseUrl, this.docPath});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.help),
      tooltip: "文档",
      onPressed: () async {
        try {
          await tryLaunchUrl(baseUrl.replace(path: '/pve-docs/$docPath'));
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "无法打开文档",
                style: ThemeData.dark().textTheme.labelLarge,
              ),
              backgroundColor: ThemeData.dark().colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }
}
