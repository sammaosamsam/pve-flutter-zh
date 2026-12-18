import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pve_flutter_frontend/widgets/firstWelcomeScreen/pve_welcome_common.dart';
import 'package:pve_flutter_frontend/utils/proxmox_colors.dart';
import 'package:pve_flutter_frontend/utils/links.dart';

// FAQ
class PveWelcomePageFAQ extends StatelessWidget {
  const PveWelcomePageFAQ({super.key});

  @override
  Widget build(BuildContext context) {
    return PveWelcomePageContent(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PveQuestion(text: "如果不使用默认端口 8006，该如何连接？"),
          const PveAnswer(text: "在地址末尾用冒号加上端口。若使用默认的 HTTPS 端口，请添加 443。"),
          const PveAnswer(
            text: "例如：192.168.1.10",
            spans: [
              TextSpan(
                text: ":443",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const PveQuestion(text: "远程控制台怎么办？"),
          const PveAnswer(text: "目前支持 Spice，也可通过 noVNC 使用 VNC。"),
          const PveQuestion(text: "哪个 Spice 客户端可用？"),
          const PveAnswer(text: '目前仅以下第三方 Spice 客户端可用：'),
          Center(
            child: OutlinedButton(
              onPressed: () {
                final isIOS = !kIsWeb && Platform.isIOS;
                final link = isIOS ? Links.aSpiceClient : Links.opaqueApp;
                launchUrl(link);
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: ProxmoxColors.supportGrey),
                foregroundColor: Colors.white,
              ),
              child: Text(!kIsWeb && Platform.isIOS ? "aSPICE Pro" : "Opaque"),
            ),
          ),
        ],
      ),
    );
  }
}
