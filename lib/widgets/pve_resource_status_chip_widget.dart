import 'package:material_ui/material_ui.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';

class StatusChip extends StatelessWidget {
  final PveResourceStatusType? status;
  final double fontzsize;
  final FontWeight fontWeight;
  final Color offlineColor;
  final Color intermediateColor;

  final Color onlineColor;
  const StatusChip({
    super.key,
    this.status,
    this.fontzsize = 12,
    this.fontWeight = FontWeight.normal,
    this.offlineColor = Colors.grey,
    this.onlineColor = const Color(0xFF21bf4b),
    this.intermediateColor = Colors.orange,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    switch (status) {
      case PveResourceStatusType.running:
        statusColor = onlineColor;
        statusText = '在线';
        break;
      case PveResourceStatusType.stopped:
        statusColor = offlineColor;
        statusText = '离线';
        break;
      case PveResourceStatusType.suspended:
        statusColor = offlineColor;
        statusText = '已挂起';
        break;
      case PveResourceStatusType.paused:
        statusColor = intermediateColor;
        statusText = '已暂停';
        break;
      case PveResourceStatusType.suspending:
        statusColor = intermediateColor;
        statusText = '正在挂起';
        break;
      case PveResourceStatusType.prelaunch:
        statusColor = offlineColor;
        statusText = '预启动';
      default:
        statusColor = offlineColor;
        statusText = '未知';
    }
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: statusColor, width: 1.8),
        borderRadius: BorderRadius.circular(3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: Text(
          statusText,
          style: TextStyle(
            color: statusColor,
            fontSize: fontzsize,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}
